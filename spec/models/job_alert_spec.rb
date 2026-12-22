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

  it "keeps the filters that the board knows, in one order" do
    alert = create(:job_alert, board_query: "worktype=remote,hybrid&utm_source=x&level=entry&q= rails ")

    expect(alert.filters).to eq("level" => "entry", "q" => "rails", "worktype" => "hybrid,remote")
    expect(build(:job_alert, user: alert.user, board_query: "q=rails&level=entry&worktype=hybrid,remote")).to be_invalid
  end

  it "is limited per user" do
    alert = create(:job_alert)
    stub_const("JobAlert::MAX_PER_USER", 1)

    expect(build(:job_alert, user: alert.user, board_query: "")).to be_invalid
    expect(alert).to be_valid
  end
end
