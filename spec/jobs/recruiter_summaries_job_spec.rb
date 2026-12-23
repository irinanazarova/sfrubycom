require "rails_helper"

describe RecruiterSummariesJob do
  let!(:recruiter) { create(:recruiter) }

  before { travel_to Time.zone.local(2026, 12, 22, 17) }

  it "writes to the work address when someone new asked, and only then" do
    perform_enqueued_jobs { described_class.perform_now }
    expect(ActionMailer::Base.deliveries).to be_empty

    travel 1.day
    candidate = create(:introduction, :in_cabinet, job: create(:job, company: recruiter.company), passed_on_at: 1.hour.ago)
    perform_enqueued_jobs { 2.times { described_class.perform_now } }

    mail = ActionMailer::Base.deliveries.sole
    expect(mail.to).to eq([recruiter.work_address])
    expect(mail.subject).to include(candidate.user.name)
    expect(mail["List-Unsubscribe"].value).to include("/unsubscription")
  end

  it "leaves out a person who withdrew before the email went" do
    candidate = create(:introduction, :in_cabinet, job: create(:job, company: recruiter.company))
    candidate.withdraw

    RecruiterMailer.with(recruiter:, candidate_ids: [candidate.id]).summary.deliver_now

    expect(ActionMailer::Base.deliveries).to be_empty
  end

  it "waits for Monday when the recruiter chose so" do
    recruiter.update!(summary_frequency: "weekly")

    expect { described_class.perform_now }.not_to have_enqueued_job(RecruiterSummaryEmailJob)
  end
end
