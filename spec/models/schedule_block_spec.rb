require "rails_helper"

describe ScheduleBlock do
  describe "validations" do
    it "needs a title unless it shows talks" do
      expect(build(:schedule_block, kind: "talks", title: nil)).to be_valid
      expect(build(:schedule_block, kind: "break", title: nil)).not_to be_valid
    end

    it "takes an https or a mailto link" do
      expect(build(:schedule_block, :event, url: "mailto:hi@sfruby.com")).to be_valid
      expect(build(:schedule_block, :event, url: "http://luma.com/x")).not_to be_valid
    end

    it "ends no earlier than it starts" do
      block = build(:schedule_block)
      block.ends_at = block.starts_at - 1.minute

      expect(block).not_to be_valid
    end
  end

  describe "#luma_url?" do
    it "is true for a link to Luma only" do
      expect(build(:schedule_block, :event, url: "https://luma.com/hackday")).to be_luma_url
      expect(build(:schedule_block, :event, url: "https://notluma.com/hackday")).not_to be_luma_url
      expect(build(:schedule_block, :event, url: "https://a|b")).not_to be_luma_url
    end
  end

  describe ".in_stage_order" do
    it "orders by the start, then a block of the whole conference first, then the main stage, the blackbox and the workshop" do
      conference = create(:conference)
      starts_at = Time.zone.parse("2030-09-09 17:00 UTC")
      workshop = create(:schedule_block, conference:, starts_at:, track: "workshop")
      main = create(:schedule_block, conference:, starts_at:, track: "main")
      later = create(:schedule_block, conference:, starts_at: starts_at + 1.hour, track: "blackbox")
      plenary = create(:schedule_block, conference:, starts_at:)

      expect(conference.schedule_blocks.in_stage_order).to eq([plenary, main, workshop, later])
    end
  end

  describe "#local_date" do
    it "is the date in the conference time zone, whatever the zone of the request, so an evening event stays on its day" do
      Time.use_zone("Europe/Berlin") do
        block = build(:schedule_block, starts_at: Time.utc(2030, 9, 10, 3))

        expect(block.local_date).to eq(Date.new(2030, 9, 9))
      end
    end
  end
end
