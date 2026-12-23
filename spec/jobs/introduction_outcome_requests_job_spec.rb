require "rails_helper"

describe IntroductionOutcomeRequestsJob do
  before { travel_to Time.zone.local(2026, 12, 20) }

  it "asks once, two weeks after the introduction went out" do
    due = create(:introduction, :passed_on, passed_on_at: 2.weeks.ago)
    create(:introduction, :passed_on, passed_on_at: 13.days.ago)
    create(:introduction, :passed_on, passed_on_at: 3.weeks.ago, reported_outcome: "talked")
    create(:introduction, :passed_on, passed_on_at: 3.weeks.ago).withdraw

    expect { described_class.perform_now }.to have_enqueued_mail(IntroductionMailer, :outcome_request).with(params: {introduction: due}, args: []).once
    expect { described_class.perform_now }.not_to have_enqueued_mail
  end
end
