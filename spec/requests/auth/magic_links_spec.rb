require "rails_helper"

describe "/auth/magic_links" do
  describe "POST /" do
    let(:form_params) { {email: user.email} }
    let(:params) { {auth_magic_link: form_params} }

    let(:request) { post auth_magic_links_path, params: }

    specify do
      expect { request }.to have_enqueued_mail(UserMailer, :magic_link)
      is_expected.to have_http_status(:ok)
      expect(response.body).to include("Check your inbox")
    end

    context "when user doesn't exist" do
      before { form_params[:email] = "unknown@example.com" }

      specify do
        expect { request }.not_to have_enqueued_mail
        expect(response.body).to include("Check your inbox")
      end

      context "when registration is open" do
        around { |ex| AppConfig.with(registration: "open", &ex) }

        it "sends a link to join, creates no account yet and says the same as for a member" do
          expect { request }.to have_enqueued_mail(UserMailer, :registration).with(params: {email: "unknown@example.com"}, args: [kind_of(String)])
            .and not_change(User, :count)
          expect(response.body).to include("Check your inbox")
        end
      end
    end

    context "with a mistyped email" do
      before { form_params[:email] = "ada@" }

      it { is_expected.to have_http_status(:unprocessable_content) }
    end

    describe "limits" do
      before do
        counting_store = ActiveSupport::Cache::MemoryStore.new
        allow(Auth::MagicLinksController.cache_store).to receive(:increment) { |*args, **options| counting_store.increment(*args, **options) }
      end

      it "stops after a few links to one address, however it is written, and still serves other addresses" do
        EmailLimited::MAX_PER_ADDRESS_PER_HOUR.times { post auth_magic_links_path, params: }
        form_params[:email] = " #{user.email.upcase}"

        expect { request }.not_to have_enqueued_mail
        is_expected.to have_http_status(:too_many_requests)
        expect(response.body).to include("Too many links for now")

        post auth_magic_links_path, params: {auth_magic_link: {email: create(:user).email}}
        expect(response).to have_http_status(:ok)
      end

      it "stops at the cap of the whole site and reports it once" do
        limit = EmailLimited::MAX_PER_HOUR
        allow(Auth::MagicLinksController.cache_store).to receive(:increment) { |key, *| key.end_with?("site") ? limit + 1 : 1 }
        allow(Rails.cache).to receive(:write).and_return(true, false)
        allow(Rails.error).to receive(:report)
        2.times { post auth_magic_links_path, params: }

        expect(Rails.error).to have_received(:report).once
        expect(response).to have_http_status(:too_many_requests)
      end

      it "counts the variants of one mailbox together" do
        EmailLimited::MAX_PER_ADDRESS_PER_HOUR.times { |n| post auth_magic_links_path, params: {auth_magic_link: {email: "ada+#{n}@example.com"}} }
        form_params[:email] = "ada@example.com"

        is_expected.to have_http_status(:too_many_requests)
      end

      it "stops one visitor who writes to many addresses, also from the neighbor addresses of an IPv6 network" do
        EmailLimited::MAX_PER_VISITOR_PER_HOUR.times { |n| post auth_magic_links_path, params: {auth_magic_link: {email: "a#{n}@example.com"}}, env: {"REMOTE_ADDR" => "2600:1700:1::#{n + 1}"} }

        post(auth_magic_links_path, params:, env: {"REMOTE_ADDR" => "2600:1700:1::ffff"})
        expect(response).to have_http_status(:too_many_requests)

        post(auth_magic_links_path, params:, env: {"REMOTE_ADDR" => "2600:1700:2::1"})
        expect(response).to have_http_status(:ok)
      end
    end

    context "without an email" do
      before { form_params[:email] = "" }

      it "shows the form again with the error, so the frame can render it" do
        expect { request }.not_to have_enqueued_mail
        is_expected.to have_http_status(:unprocessable_content)
        expect(response.body).to include('aria-invalid="true"', "magic-link-email-error")
      end
    end
  end

  describe "GET /:id" do
    let(:token) { Auth::MagicLink.generate_for(user) }
    let(:request) { get "/auth/magic_links/#{ERB::Util.url_encode(token)}" }

    specify do
      is_expected.to redirect_to("/")
    end

    context "with a saved path" do
      before { get "/admin" }

      specify do
        is_expected.to redirect_to(%r{/admin/?\z})
      end
    end

    context "with invalid token" do
      let(:token) { "invalid" }

      specify do
        is_expected.to redirect_to("/auth/sign_in")
      end
    end
  end
end
