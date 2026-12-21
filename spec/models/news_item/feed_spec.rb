require "rails_helper"

describe NewsItem::Feed do
  let_it_be(:community) { create(:news_item, category: "community", headline: "Blue Ridge Ruby returns") }
  let_it_be(:product) { create(:news_item, category: "product", headline: "Rails 8.2 ships") }
  let_it_be(:funding) { create(:news_item, category: "funding", headline: "Gusto raises a Series F") }

  let(:feed) { described_class.new(NewsItem.all, filters:) }
  let(:filters) { {} }

  describe "#results" do
    specify "with no filters" do
      expect(feed.results).to contain_exactly(funding, product, community)
    end

    specify "?category=funding,product: the categories widen the results" do
      filters["category"] = "funding,product,unknown"

      expect(feed.results).to contain_exactly(funding, product)
      expect(feed.params).to eq("category" => "funding,product")
    end

    specify "?category=funding,product&q=rails: the search narrows them" do
      filters.merge!("category" => "funding,product", "q" => "rails")

      expect(feed.results).to eq([product])
    end
  end

  describe "#categories" do
    it "offers the categories that have news, in the order of the page, and marks the selected ones" do
      filters["category"] = "product"

      expect(feed.categories.map { [it.key, it.selected] }).to eq([["funding", false], ["product", true], ["community", false]])
    end
  end

  describe "#params_toggling" do
    it "adds a category, or removes one that is selected, and keeps the search" do
      filters.merge!("category" => "product", "q" => "rails")

      expect(feed.params_toggling("funding")).to eq("category" => "funding,product", "q" => "rails")
      expect(feed.params_toggling("product")).to eq("q" => "rails")
    end
  end
end
