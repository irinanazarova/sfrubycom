require "rails_helper"

describe "/speak" do
  let(:meetup) { create(:event, starts_at: 3.weeks.from_now) }

  describe "GET /" do
    let(:params) { {} }
    let(:request) { get "/speak", params: }

    it { is_expected.to have_http_status(:ok) }

    it "is never kept by the proxy with a draft" do
      host! AppConfig.canonical_host
      params[:draft] = create(:proposal_draft).link_token

      is_expected.to have_http_status(:ok)
      expect(response.headers["Cache-Control"]).to include("private")
    end

    specify "with a draft" do
      params[:draft] = create(:proposal_draft).link_token

      expect { request }.not_to change(Proposal, :count)
      expect(response.body).to include("Three minutes of CI")
    end

    specify "with a draft link that is not ours" do
      params[:draft] = "1"

      is_expected.to have_http_status(:ok)
    end

    it "tells a guest when the draft is gone" do
      params[:draft] = create(:proposal_draft).tap(&:destroy!).link_token

      is_expected.to have_http_status(:ok)
      expect(response.body).to include("That talk was sent already")
    end

    specify "with a malformed draft link" do
      params[:draft] = ["1"]

      is_expected.to have_http_status(:ok)
    end

    it "still shows a draft whose meetup was deleted" do
      draft = create(:proposal_draft)
      draft.update!(content: draft.content.merge("event_ids" => [meetup.id]))
      meetup.destroy!
      params[:draft] = draft.link_token

      is_expected.to have_http_status(:ok)
      expect(response.body).to include("Three minutes of CI")
    end

    context "with the link of a draft that was sent", :signed_in do
      before { params[:draft] = create(:proposal_draft).tap(&:destroy!).link_token }

      it { is_expected.to redirect_to("/my/talks") }
    end

    context "N+1", :n_plus_one do
      populate { |n| create_list(:company, n).each { create(:event, starts_at: 3.weeks.from_now, host_company: it) } }

      specify { expect { get "/speak" }.to perform_constant_number_of_queries }
      specify("/speak.md") { expect { get "/speak.md" }.to perform_constant_number_of_queries }
    end
  end

  describe "POST /" do
    let(:form_params) do
      {title: "Three minutes of CI", description: "Now it takes 3.", duration_minutes: "20", speaker_name: "Ada", company_name: "Engines", links_text: "github.com/ada", open_to_later_dates: "0", event_ids: ["", meetup.id.to_s]}
    end
    let(:params) { {proposal: form_params} }
    let(:request) { post "/speak", params: }

    it "keeps the talk of a guest and asks them to sign in" do
      expect { request }.to change(Proposal::Draft, :count).by(1).and not_change(Proposal, :count)
      is_expected.to redirect_to("/auth/sign_in")
    end

    specify "of a guest, without a date" do
      form_params[:event_ids] = [""]

      expect { request }.not_to change(Proposal::Draft, :count)
      is_expected.to have_http_status(:unprocessable_content)
    end

    it "brings a member back to their talk, also when the email is opened in another browser" do
      allow(UserMailer).to receive(:with).and_call_original
      token = nil
      allow(Auth::MagicLink).to receive(:generate_for).and_wrap_original { |original, *args, **options| token = original.call(*args, **options) }
      request
      post "/auth/magic_links", params: {auth_magic_link: {email: user.email}}
      reset!

      get auth_magic_link_path(id: token)

      expect(response).to redirect_to(%r{/speak\?draft=})
      follow_redirect!
      expect(response.body).to include("Three minutes of CI")
      expect(Proposal.count).to eq(0)
    end

    it "brings a new person back to their talk after they join by email in another browser" do
      token = nil
      allow(Auth::RegistrationToken).to receive(:generate).and_wrap_original { |original, *args, **options| token = original.call(*args, **options) }
      AppConfig.with(registration: "open") do
        request
        post "/auth/magic_links", params: {auth_magic_link: {email: "new@example.com"}}
        reset!
        get new_auth_registration_path(token:)
        post "/auth/registrations", params: {auth_registration: {token:, name: "Grace"}}
      end

      expect(response).to redirect_to(%r{/speak\?draft=})
    end

    it "shows the talk again when one visitor sends too many" do
      counting_store = ActiveSupport::Cache::MemoryStore.new
      allow(ProposalsController.cache_store).to receive(:increment) { |*args, **options| counting_store.increment(*args, **options) }
      ProposalsController::MAX_PER_HOUR.times { post "/speak", params: }

      is_expected.to have_http_status(:too_many_requests)
      expect(response.body).to include("Three minutes of CI")
    end

    context "when signed in", :signed_in do
      it "sends a talk once, also from two devices" do
        post("/speak", params:)

        expect { request }.not_to change(Proposal, :count)
        is_expected.to redirect_to("/my/talks/#{user.proposals.sole.id}")
      end

      it "keeps the changes of a talk that was sent before" do
        post("/speak", params:)
        form_params[:duration_minutes] = "30"

        expect { request }.not_to change(Proposal, :count)
        expect(user.proposals.sole.duration_minutes).to eq(30)
      end

      it "sends the talk" do
        expect { request }.to change(user.proposals, :count).by(1)
        proposal = user.proposals.sole
        is_expected.to redirect_to("/my/talks/#{proposal.id}")
        expect(proposal).to have_attributes(title: "Three minutes of CI", duration_minutes: 20, links: ["https://github.com/ada"], events: [meetup])
      end

      it "removes the draft that it came from" do
        draft = create(:proposal_draft)
        params[:draft] = draft.link_token

        expect { request }.to change(Proposal::Draft, :count).by(-1)
      end

      specify "without a title" do
        form_params[:title] = ""

        expect { request }.not_to change(Proposal, :count)
        is_expected.to have_http_status(:unprocessable_content)
      end
    end
  end
end
