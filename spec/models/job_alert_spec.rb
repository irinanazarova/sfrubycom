require "rails_helper"

describe JobAlert do
  describe "#take_new_jobs" do
    let(:alert) { create(:job_alert, board_query: "level=entry", covered_until: Time.zone.local(2026, 12, 1, 8)) }

    let!(:new_job) { create(:job, title: "Junior Engineer") }

    before do
      new_job.update_columns(live_at: Time.zone.local(2026, 12, 2))
      create(:job, title: "Junior Engineer, seen before").update_columns(live_at: alert.covered_until)
      create(:job, title: "Staff Engineer").update_columns(live_at: Time.zone.local(2026, 12, 2))
      create(:job, :archived, title: "Junior Engineer, closed").update_columns(live_at: Time.zone.local(2026, 12, 2))
      travel_to Time.zone.local(2026, 12, 3, 8)
    end

    it "takes the listed jobs that match and turned live since the last time, once" do
      expect(alert.take_new_jobs).to eq([new_job])
      expect(alert.reload.covered_until).to eq(Time.current)
      expect(alert.take_new_jobs).to be_empty
    end
  end

  describe "#filters" do
    it "has the filters that the board knows" do
      alert = build(:job_alert, board_query: "worktype=remote,hybrid&utm_source=x&level=entry&q= rails ")

      expect(alert.filters).to eq("level" => "entry", "q" => "rails", "worktype" => "hybrid,remote")
    end

    it "keeps the company of the building that led to the alert" do
      expect(build(:job_alert, board_query: "company=trmnl").filters).to eq("company" => "trmnl")
    end
  end

  describe "#valid?" do
    let(:alert) { create(:job_alert, board_query: "level=entry&worktype=hybrid,remote") }

    it "refuses the same filters in another order" do
      same = build(:job_alert, user: alert.user, board_query: "worktype=remote,hybrid&level=entry")

      expect(same).to be_invalid
      expect(same.errors).to be_of_kind(:board_query, :taken)
    end

    it "limits the alerts of a person, and keeps the ones they have valid" do
      stub_const("JobAlert::MAX_PER_USER", 1)
      extra = build(:job_alert, user: alert.user, board_query: "")

      expect(extra).to be_invalid
      expect(extra.errors).to be_of_kind(:base, :too_many)
      expect(alert).to be_valid
    end
  end
end
