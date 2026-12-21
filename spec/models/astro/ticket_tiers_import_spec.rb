require "rails_helper"

describe Astro::TicketTiersImport do
  subject(:import) { described_class.new(astro:) }

  let(:astro) { AstroData.new(root: Rails.root.join("spec/fixtures/astro")) }
  let!(:conference_2026) { create(:conference, year: 2026, starts_on: Date.new(2026, 11, 10), ends_on: Date.new(2026, 11, 12)) }
  let!(:conference_2027) { create(:conference, year: 2027) }

  describe "#call" do
    it "imports the 2026 tiers in order: a live tier is on sale, and its deadline is the Pacific date" do
      import.call

      expect(conference_2026.ticket_tiers.map { it.slice(:name, :price_usd, :on_sale, :ends_on).values }).to eq([
        ["Early bird", 350, false, nil],
        ["Late bird", 500, true, Date.new(2026, 11, 8)],
        ["Company-sponsored", 650, true, nil]
      ])
    end

    it "imports the 2027 early bird, which closes in the year of the conference" do
      import.call

      expect(conference_2027.ticket_tiers.map { it.slice(:name, :price_usd, :on_sale, :ends_on).values }).to eq([["Early bird", 199, true, Date.new(2027, 4, 30)]])
    end

    it "updates a tier by its name and deletes the tiers that left the files" do
      early_bird = create(:ticket_tier, conference: conference_2027, name: "Early bird", price_usd: 99)
      gone = create(:ticket_tier, conference: conference_2027, name: "Blind bird")

      import.call

      expect(early_bird.reload.price_usd).to eq(199)
      expect(TicketTier.exists?(gone.id)).to be(false)
    end
  end
end
