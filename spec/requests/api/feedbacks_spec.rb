require "rails_helper"

describe "/api/feedbacks" do
  let(:api_token) { create(:api_token) }
  let(:headers) { {"Authorization" => "Bearer #{api_token.plain_token}"} }
  let!(:feedback) { create(:feedback) }

  describe "GET /" do
    let(:request) { get "/api/feedbacks", headers: }

    it "does not say who wrote the feedback" do
      is_expected.to have_http_status(:ok)
      expect(response.parsed_body.sole).to include("message" => feedback.message)
      expect(response.parsed_body.sole).not_to include("user_id")
    end
  end

  describe "PATCH /:id" do
    let(:theme) { create(:feedback_theme) }
    let(:form_params) { {theme_id: theme.id} }
    let(:request) { patch "/api/feedbacks/#{feedback.id}", params: {attributes: form_params}, headers:, as: :json }

    it "puts the feedback into a theme" do
      expect { request }.to change { feedback.reload.theme }.to(theme)
    end

    it "cannot change the message" do
      form_params[:message] = "All good"

      is_expected.to have_http_status(:unprocessable_content)
    end
  end
end

describe "/api/feedback_themes" do
  let(:headers) { {"Authorization" => "Bearer #{create(:api_token).plain_token}"} }

  describe "PATCH /:id" do
    let(:theme) { create(:feedback_theme) }
    let(:request) { patch "/api/feedback_themes/#{theme.id}", params: {attributes: {status: "shipped"}}, headers:, as: :json }

    it "leaves the status to an organizer" do
      is_expected.to have_http_status(:unprocessable_content)
      expect(theme.reload).to be_reported
    end
  end
end
