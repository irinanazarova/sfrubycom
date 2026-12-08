require "rails_helper"

describe "/news" do
  describe "GET /" do
    let(:params) { {} }
    let(:request) { get "/news", params: }

    it { is_expected.to have_http_status(:ok) }

    context "with news" do
      before_all do
        create(:news_item, :with_reaction, company: create(:company))
        create(:news_item, category: "product")
      end

      it { is_expected.to have_http_status(:ok) }

      specify "?category=funding,product&q=gusto" do
        params.merge!(category: "funding,product", q: "gusto")

        is_expected.to have_http_status(:ok)
      end
    end

    context "N+1", :n_plus_one do
      populate { |n| create_list(:news_item, n, :with_reaction, company: create(:company)) }

      specify do
        expect { get "/news" }.to perform_constant_number_of_queries
      end
    end
  end

  describe "GET /rss.xml" do
    let(:request) { get "/news/rss.xml" }

    let_it_be(:item) { create(:news_item, slug: "gusto-series-f", summary: "Gusto raised $200M.", source: "TechCrunch", published_on: Date.new(2026, 11, 3)) }
    let(:entry) { Hash.from_xml(response.body).dig("rss", "channel", "item") }

    specify do
      is_expected.to have_http_status(:ok)
      expect(response.media_type).to eq("application/rss+xml")
    end

    it "keeps the fields of the Astro feed, so readers do not see old news as new" do
      request

      expect(entry).to include(
        "guid" => "sfruby-news-gusto-series-f",
        "pubDate" => "Tue, 03 Nov 2026 12:00:00 GMT",
        "description" => "Gusto raised $200M. (via TechCrunch)"
      )
      expect(Nokogiri::XML(response.body).at_xpath("//item/guid")["isPermaLink"]).to eq("false")
    end
  end
end
