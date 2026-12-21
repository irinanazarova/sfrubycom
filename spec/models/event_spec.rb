require "rails_helper"

describe Event do
  describe ".on_local_date" do
    it "finds the event that starts on the date in its own time zone, also when that is the next day in UTC" do
      evening = create(:event, starts_at: Time.find_zone("America/Los_Angeles").local(2026, 1, 22, 18))
      create(:event, starts_at: Time.find_zone("America/Los_Angeles").local(2026, 1, 23, 18))

      expect(described_class.on_local_date(Date.new(2026, 1, 22))).to eq(evening)
      expect(described_class.on_local_date(Date.new(2026, 1, 21))).to be_nil
    end
  end

  describe ".not_over" do
    it "lists the events that have not ended, soonest first" do
      now = Time.zone.local(2026, 12, 7, 12)
      later = create(:event, starts_at: now + 2.weeks)
      running = create(:event, starts_at: now - 1.hour, ends_at: now + 2.hours)
      create(:event, starts_at: now - 1.week)

      expect(described_class.not_over(now)).to eq([running, later])
    end
  end
end
