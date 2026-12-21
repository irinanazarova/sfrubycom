require "rails_helper"

describe Event do
  describe ".not_over" do
    it "lists the events that have not ended, soonest first" do
      now = Time.zone.local(2026, 12, 7, 12)
      later = create(:event, starts_at: now + 2.weeks)
      running = create(:event, starts_at: now - 1.hour, ends_at: now + 2.hours)
      create(:event, starts_at: now - 1.week)

      expect(described_class.not_over(now)).to eq([running, later])
    end
  end

  describe ".next_meetup" do
    it "is the soonest meetup that has not ended, whatever comes before it" do
      now = Time.zone.local(2026, 12, 7, 12)
      create(:event, kind: "workshop", starts_at: now + 1.day)
      next_meetup = create(:event, kind: "meetup", starts_at: now + 1.week)
      create(:event, kind: "meetup", starts_at: now + 5.weeks)
      create(:event, kind: "meetup", starts_at: now - 1.week)

      expect(described_class.next_meetup(now)).to eq(next_meetup)
    end
  end
end
