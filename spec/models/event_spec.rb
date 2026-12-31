require "rails_helper"

describe Event do
  describe ".not_over" do
    it "lists the events that have not ended" do
      now = Time.zone.local(2026, 12, 7, 12)
      later = create(:event, starts_at: now + 2.weeks)
      running = create(:event, starts_at: now - 1.hour, ends_at: now + 2.hours)
      create(:event, starts_at: now - 1.week)

      expect(described_class.not_over(now)).to contain_exactly(running, later)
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

  describe "#place_name" do
    it "names the host company, else the venue" do
      expect(build(:event, host_company: build(:company, name: "Datadog"), venue: "Datadog HQ").place_name).to eq("Datadog")
      expect(build(:event, host_company: nil, venue: "Datadog HQ").place_name).to eq("Datadog HQ")
    end
  end

  describe "#over?" do
    let(:event) { build(:event, starts_at: Time.utc(2026, 12, 16, 2), ends_at: Time.utc(2026, 12, 16, 5)) }

    it "is over after its end" do
      expect(event).not_to be_over(Time.utc(2026, 12, 16, 5))
      expect(event).to be_over(Time.utc(2026, 12, 16, 5, 1))
    end
  end
end
