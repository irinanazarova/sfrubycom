require "rails_helper"

describe "/no-such-page" do
  describe "GET /", :error_pages do
    let(:request) { get "/no-such-page" }

    it "is a page of the site" do
      is_expected.to have_http_status(:not_found)
      expect(response.media_type).to eq("text/html")
    end
  end
end
