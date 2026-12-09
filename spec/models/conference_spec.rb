require "rails_helper"

describe Conference do
  describe ".upcoming" do
    let_it_be(:past) { create(:conference, year: 2026, starts_on: Date.new(2026, 11, 10), ends_on: Date.new(2026, 11, 12)) }
    let_it_be(:next_one) { create(:conference, year: 2027, starts_on: Date.new(2027, 9, 9)) }

    it "is the next conference to end" do
      expect(described_class.upcoming(Date.new(2026, 12, 4))).to eq(next_one)
    end

    it "is the current one while it runs" do
      expect(described_class.upcoming(Date.new(2026, 11, 11))).to eq(past)
    end

    it "is the last one when none is ahead" do
      expect(described_class.upcoming(Date.new(2028, 1, 1))).to eq(next_one)
    end
  end

  describe "#ticket_url" do
    it "puts the placement in utm_source, the one UTM that Luma keeps for each registration" do
      conference = build(:conference, year: 2027, luma_url: "https://luma.com/sfrubyconf2027")

      expect(conference.ticket_url("header")).to eq(
        "https://luma.com/sfrubyconf2027?utm_campaign=conf2027&utm_medium=site&utm_source=sfruby-header"
      )
    end
  end

  describe "#edition" do
    it "counts from the first conference in 2025" do
      expect(build(:conference, year: 2027).edition).to eq(3)
    end
  end

  describe "#previous" do
    it "is the conference of the year before, if there was one" do
      first = create(:conference, year: 2041)
      second = create(:conference, year: 2042)

      expect([second.previous, first.previous]).to eq([first, nil])
    end
  end

  describe "#sponsors_count" do
    it "counts each sponsoring company once, without the organizers" do
      conference = create(:conference)
      company = create(:company)
      create(:sponsorship, sponsor_tier: create(:sponsor_tier, conference:), company:)
      create(:sponsorship, sponsor_tier: create(:sponsor_tier, conference:), company:)
      create(:sponsorship, sponsor_tier: create(:sponsor_tier, conference:))
      create(:sponsorship, sponsor_tier: create(:sponsor_tier, conference:, organizers: true))

      expect(conference.sponsors_count).to eq(2)
    end
  end

  describe "validations" do
    it "ends on or after its start" do
      conference = build(:conference, starts_on: Date.new(2027, 9, 9), ends_on: Date.new(2027, 9, 8))

      expect(conference).not_to be_valid
      expect(conference.errors[:ends_on]).to include("must be on or after the start date")
    end

    it "takes an https Luma URL only" do
      expect(build(:conference, luma_url: "http://luma.com/sfrubyconf2027")).not_to be_valid
      expect(build(:conference, luma_url: "https://luma.com/sfrubyconf2027\njavascript:alert(1)")).not_to be_valid
    end

    it "reports a missing start date once" do
      conference = build(:conference, starts_on: nil, ends_on: Date.new(2027, 9, 9))

      expect(conference).not_to be_valid
      expect(conference.errors[:ends_on]).to be_empty
    end
  end
end
