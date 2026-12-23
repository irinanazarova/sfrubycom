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

    it "asks crawlers to skip the filtered job boards, except the entry-level one and tracked links" do
      host! "localhost"

      is_expected.to have_http_status(:ok)
      expect(response.body).to start_with(<<~TEXT)
        User-agent: *
        Content-Signal: search=yes, ai-input=yes, ai-train=yes
        Allow: /jobs?level=entry$
        Allow: /jobs?level=entry&utm_
        Disallow: /jobs?worktype=
        Disallow: /jobs?geo=
        Disallow: /jobs?level=
        Disallow: /jobs?industry=
        Disallow: /jobs?stage=
        Disallow: /jobs?salary=
        Disallow: /jobs?q=
        Disallow: /jobs?company=
        Disallow: /admin
        Disallow: /api
        Disallow: /dev
        Allow: /

        Sitemap: http://localhost:3000/sitemap.xml
      TEXT
    end

    it "lets crawlers read the noindex header of another host" do
      is_expected.to have_http_status(:ok)
      expect(response.body).to eq("User-agent: *\nAllow: /\n")
      expect(response.headers["x-robots-tag"]).to eq("noindex, nofollow")
    end
  end
end
