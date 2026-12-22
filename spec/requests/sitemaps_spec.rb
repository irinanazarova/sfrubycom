require "rails_helper"

describe "/sitemap.xml" do
  describe "GET /" do
    let(:request) { get "/sitemap.xml" }

    it "lists the canonical URL of every site page" do
      is_expected.to have_http_status(:ok)
      expect(response.media_type).to eq("application/xml")
      expect(Nokogiri::XML(response.body).remove_namespaces!.xpath("//loc").map(&:text))
        .to eq(SitePage.all.map { "http://localhost:3000#{it.path}" })
    end

    it "lists the published posts" do
      create(:post, title: "Out now")
      create(:post, :draft, title: "Not yet")

      is_expected.to have_http_status(:ok)
      expect(response.body).to include("http://localhost:3000/blog/out-now")
      expect(response.body).not_to include("not-yet")
    end
  end
end
