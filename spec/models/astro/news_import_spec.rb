require "rails_helper"

describe Astro::NewsImport do
  subject(:import) { described_class.new(astro:) }

  let(:astro) { AstroData.new(root: Rails.root.join("spec/fixtures/astro")) }
  let!(:unicorn) { create(:company, slug: "unicorn-co", name: "Unicorn Co") }

  it "imports the news with their reactions, and finds the company the news is about" do
    import.call

    item = NewsItem.find_by!(slug: "unicorn-series-c")
    expect(item).to have_attributes(published_on: Date.new(2026, 11, 3), category: "funding", source: "TechCrunch", company: unicorn)
    expect(item.reactions.map { it.slice(:author, :title, :url).values }).to eq([["Ada Lovelace", "What the round means", "https://ada.example.com/round"]])
    expect(NewsItem.find_by!(slug: "rails-8-2").company).to be_nil
  end

  it "keeps the order of the file within a day, also for news added below news that exist" do
    create(:news_item, slug: "unicorn-series-c", published_on: Date.new(2026, 11, 3))

    import.call

    expect(NewsItem.newest_first.pluck(:slug)).to eq(%w[unicorn-series-c rails-8-2])
  end

  it "deletes the news that left the file" do
    gone = create(:news_item, :with_reaction)

    import.call

    expect(NewsItem.exists?(gone.id)).to be(false)
  end

  it "can run again" do
    import.call

    expect { import.call }.not_to change { [NewsItem.count, NewsItem::Reaction.count, Company.count] }
  end
end
