require "rails_helper"

describe "/robots.txt" do
  describe "GET /" do
    let(:request) { get "/robots.txt" }

    it "lets every crawler in on the canonical host and points it at the sitemap" do
      host! "localhost"

      is_expected.to have_http_status(:ok)
      expect(response.media_type).to eq("text/plain")
      expect(response.body).to include("Content-Signal: search=yes, ai-input=yes, ai-train=yes", "Allow: /\n", "Sitemap: http://localhost:3000/sitemap.xml")
    end

    it "keeps crawlers off the filtered job boards, except the entry-level one that we share" do
      host! "localhost"

      is_expected.to have_http_status(:ok)
      expect(response.body).to include("Disallow: /jobs?\n", "Allow: /jobs?level=entry$\n")
    end

    it "lets crawlers read the noindex header of another host" do
      is_expected.to have_http_status(:ok)
      expect(response.body).to eq("User-agent: *\nAllow: /\n")
      expect(response.headers["x-robots-tag"]).to eq("noindex, nofollow")
    end
  end
end
