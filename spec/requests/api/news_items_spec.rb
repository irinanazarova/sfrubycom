require "rails_helper"

describe "/api/news_items" do
  let(:headers) { {"Authorization" => "Bearer #{create(:api_token).plain_token}"} }

  describe "PATCH /:slug" do
    let_it_be(:news_item) { create(:news_item) }

    let(:form_params) { {} }
    let(:params) { {attributes: form_params} }
    let(:request) { patch "/api/news_items/#{news_item.slug}", params:, headers:, as: :json }

    specify "with a company that does not exist" do
      form_params[:company_id] = 0

      is_expected.to have_http_status(:unprocessable_content)
      expect(response.parsed_body["error"]).to start_with("The database refused these values")
    end

    specify "with a number that is too large for the database" do
      form_params[:company_id] = 10**20

      is_expected.to have_http_status(:unprocessable_content)
    end

    specify "without a position" do
      form_params[:position] = nil

      is_expected.to have_http_status(:unprocessable_content)
    end
  end
end
