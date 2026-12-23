require "rails_helper"

describe FeedbackRequestsJob do
  let(:perform) { described_class.perform_now }

  before { travel_to Time.zone.local(2026, 12, 20) }

  it "asks each engineer once, three days after they joined" do
    joined = create(:user, created_at: 3.days.ago)
    create(:user, created_at: 2.days.ago)
    create(:user, :admin, created_at: 4.days.ago)
    create(:user, audience: "recruiter", created_at: 4.days.ago)

    expect { perform }.to have_enqueued_mail(FeedbackMailer, :request_answers).with(params: {user: joined}, args: []).once
    expect { described_class.perform_now }.not_to have_enqueued_mail
  end
end
