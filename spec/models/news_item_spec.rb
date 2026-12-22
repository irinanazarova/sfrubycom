require "rails_helper"

describe NewsItem do
  describe "#lead_sentence" do
    it "takes the first sentence of the summary" do
      item = build(:news_item, summary: "Gusto raised $200M at a $10B valuation from Fidelity and others. The round funds payroll.")

      expect(item.lead_sentence).to eq("Gusto raised $200M at a $10B valuation from Fidelity and others.")
    end

    it "reads past decimals, versions and abbreviations" do
      item = build(:news_item, summary: "Acme Inc. Holdings raised $2.5B for v0.10 of its engine in the U.S. Market. More news follows.")

      expect(item.lead_sentence).to eq("Acme Inc. Holdings raised $2.5B for v0.10 of its engine in the U.S. Market.")
    end

    it "keeps going past a lead too short to stand alone" do
      item = build(:news_item, summary: "May 15-16. Blue Ridge Ruby returns to Asheville with two days of talks. Tickets are on sale.")

      expect(item.lead_sentence).to eq("May 15-16. Blue Ridge Ruby returns to Asheville with two days of talks.")
    end

    it "keeps going past a short lead when the rest ends in a quote" do
      item = build(:news_item, summary: "Big news. The founder said \"We love Ruby.\"")

      expect(item.lead_sentence).to eq("Big news. The founder said \"We love Ruby.\"")
    end

    it "takes the whole summary when it has no sentence end" do
      expect(build(:news_item, summary: "Rails 8.2 is out").lead_sentence).to eq("Rails 8.2 is out")
    end
  end

  describe ".matching" do
    it "finds the query in the headline, the summary, the source or the company name, ignoring case" do
      by_company = create(:news_item, headline: "A record quarter", summary: "Revenue rose.", source: "SEC", company: create(:company, name: "Shopify"))
      by_summary = create(:news_item, headline: "A new release", summary: "Shopify ships an update.", source: "Blog")
      create(:news_item, headline: "Other news", summary: "Nothing here.", source: "Blog")

      expect(described_class.matching("shopify")).to contain_exactly(by_company, by_summary)
    end

    it "reads % and _ in the query as text" do
      create(:news_item, summary: "Downloads grew 100 times.")
      with_percent = create(:news_item, summary: "Downloads grew 100% in a year.")

      expect(described_class.matching("100%")).to contain_exactly(with_percent)
    end
  end

  describe ".newest_first" do
    it "orders by the date, then by the position within a day, then the newest first" do
      second = create(:news_item, published_on: Date.new(2026, 11, 3), position: 1)
      first = create(:news_item, published_on: Date.new(2026, 11, 3), position: 0)
      added_later = create(:news_item, published_on: Date.new(2026, 11, 3), position: 0)
      older = create(:news_item, published_on: Date.new(2026, 11, 1))

      expect(described_class.newest_first).to eq([added_later, first, second, older])
    end
  end

  describe "#source" do
    it "is nil when blank" do
      expect(build(:news_item, source: " ").source).to be_nil
    end
  end
end
