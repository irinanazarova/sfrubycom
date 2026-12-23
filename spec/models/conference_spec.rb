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

  describe ".sponsored" do
    it "has the conferences with a sponsor, the organizers not counted" do
      sponsored = create(:conference)
      create(:sponsorship, sponsor_tier: create(:sponsor_tier, conference: sponsored))
      organized = create(:conference)
      create(:sponsorship, sponsor_tier: create(:sponsor_tier, conference: organized, organizers: true))
      create(:sponsor_tier, conference: create(:conference))

      expect(described_class.sponsored).to contain_exactly(sponsored)
    end
  end

  describe "#lowest_sponsorship_usd" do
    let(:conference) { create(:conference) }

    it "is the lowest price of the packages that are still available" do
      create(:sponsor_package, conference:, price_usd: 4_000, slots: 1, slots_claimed: 1)
      create(:sponsor_package, conference:, price_usd: 10_000)
      create(:sponsor_package, conference:, price_usd: nil)

      expect(conference.lowest_sponsorship_usd).to eq(10_000)
    end

    it "is blank when no package is on sale" do
      create(:sponsor_package, conference:, price_usd: 4_000, on_sale: false)

      expect(conference.lowest_sponsorship_usd).to be_nil
    end
  end

  describe "#current_ticket_tier" do
    let_it_be(:conference) { create(:conference, year: 2027, time_zone: "America/Los_Angeles") }
    let_it_be(:sold_out) { create(:ticket_tier, conference:, name: "Super early bird", on_sale: false, position: 0) }
    let_it_be(:early_bird) { create(:ticket_tier, conference:, name: "Early bird", ends_on: Date.new(2027, 4, 30), position: 1) }
    let_it_be(:regular) { create(:ticket_tier, conference:, name: "Regular", position: 2) }

    it "is the first tier on sale, through its last day" do
      expect(conference.current_ticket_tier(Date.new(2027, 4, 30))).to eq(early_bird)
    end

    it "is the next tier once a tier's last day is over" do
      expect(conference.current_ticket_tier(Date.new(2027, 5, 1))).to eq(regular)
    end

    it "counts the last day in the conference's time zone, whatever the zone of the request" do
      travel_to Time.utc(2027, 5, 1, 6) do
        Time.use_zone("Asia/Tokyo") { expect(conference.current_ticket_tier).to eq(early_bird) }
      end
    end

    it "is nil when no tier is on sale" do
      regular.update!(on_sale: false)

      expect(conference.current_ticket_tier(Date.new(2027, 5, 1))).to be_nil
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

  describe "#day_number" do
    it "counts the days of the conference from 1" do
      conference = build(:conference, starts_on: Date.new(2026, 11, 10), ends_on: Date.new(2026, 11, 12))

      expect([conference.day_number(Date.new(2026, 11, 10)), conference.day_number(Date.new(2026, 11, 12))]).to eq([1, 3])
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

  describe "#over?" do
    let(:conference) { build(:conference, starts_on: Date.new(2026, 11, 10), ends_on: Date.new(2026, 11, 12)) }

    it "is over from the day after its last day, in its own time zone" do
      expect(conference).not_to be_over(Time.find_zone!("America/Los_Angeles").local(2026, 11, 12, 23).in_time_zone("Asia/Tokyo"))
      expect(conference).to be_over(Time.find_zone!("America/Los_Angeles").local(2026, 11, 13))
    end
  end
end
