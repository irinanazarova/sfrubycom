require "rails_helper"

%w[/sfruby-2027-prospectus.pdf /sfruby_prospectus.pdf].each do |path|
  describe path do
    describe "GET /" do
      let(:request) { get path }

      it "is shared by link only" do
        is_expected.to have_http_status(:ok)
        expect(response.headers["x-robots-tag"]).to eq("noindex, nofollow")
      end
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
