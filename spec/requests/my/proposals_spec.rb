require "rails_helper"

describe "/my/talks", :signed_in do
  let(:proposal) { create(:proposal, user:) }

  describe "GET /" do
    let(:request) { get "/my/talks" }

    it { is_expected.to have_http_status(:ok) }

    context "N+1", :n_plus_one do
      populate { |n| create_list(:proposal, n, user:) }

      specify { expect { get "/my/talks" }.to perform_constant_number_of_queries }
    end
  end

  describe "GET /:id" do
    let(:request) { get "/my/talks/#{proposal.id}" }

    it { is_expected.to have_http_status(:ok) }

    context "with a talk of another person" do
      let(:proposal) { create(:proposal) }

      it { is_expected.to have_http_status(:not_found) }
    end
  end

  describe "GET /:id/edit" do
    let(:request) { get "/my/talks/#{proposal.id}/edit" }

    it { is_expected.to have_http_status(:ok) }

    context "when withdrawn" do
      let(:proposal) { create(:proposal, :withdrawn, user:) }

      it { is_expected.to redirect_to("/my/talks/#{proposal.id}") }
    end
  end

  describe "PATCH /:id" do
    let(:form_params) { {title: "Two minutes of CI"} }
    let(:request) { patch "/my/talks/#{proposal.id}", params: {proposal: form_params} }

    specify do
      expect { request }.to change { proposal.reload.title }.to("Two minutes of CI")
      is_expected.to redirect_to("/my/talks/#{proposal.id}")
    end

    specify "with a date that closed meanwhile" do
      form_params[:event_ids] = [create(:event, starts_at: 1.hour.ago).id]

      is_expected.to have_http_status(:unprocessable_content)
      expect(response.body).to include("not open anymore", "Two minutes of CI")
    end

    specify "without a title" do
      form_params[:title] = ""

      is_expected.to have_http_status(:unprocessable_content)
    end

    context "with a talk of another person" do
      let(:proposal) { create(:proposal) }

      it { is_expected.to have_http_status(:not_found) }
    end
  end

  describe "DELETE /:id" do
    let(:request) { delete "/my/talks/#{proposal.id}" }

    specify do
      expect { request }.to change { proposal.reload.withdrawn? }.to(true)
      is_expected.to redirect_to("/my/talks/#{proposal.id}")
    end
  end
end
