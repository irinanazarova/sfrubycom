require "rails_helper"

describe "/sfruby-2027-prospectus.pdf" do
  describe "GET /" do
    let(:request) { get "/sfruby-2027-prospectus.pdf" }

    it "is shared by link only" do
      is_expected.to have_http_status(:ok)
      expect(response.headers["x-robots-tag"]).to eq("noindex, nofollow")
    end
  end
end

describe "/.well-known/atproto-did" do
  describe "GET /" do
    let(:request) { get "/.well-known/atproto-did" }

    it "verifies the Bluesky handle sfruby.com" do
      is_expected.to have_http_status(:ok)
      expect(response.media_type).to eq("text/plain")
      expect(response.body).to start_with("did:plc:")
    end
  end
end
