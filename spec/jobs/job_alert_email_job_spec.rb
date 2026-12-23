require "rails_helper"

describe JobAlertEmailJob do
  let(:alert) { create(:job_alert, board_query: "") }
  let(:deliver) { described_class.perform_now(alert) }

  it "sends no email without new jobs" do
    expect { deliver }.not_to have_enqueued_mail
  end

  it "emails the new jobs with a one-click way out" do
    create(:job, title: "Rails Engineer")

    perform_enqueued_jobs { deliver }

    mail = ActionMailer::Base.deliveries.last
    expect(mail.to).to eq([alert.user.email])
    expect(mail.subject).to start_with("New Ruby job: Rails Engineer at")
    expect(mail.header["List-Unsubscribe-Post"].value).to eq("List-Unsubscribe=One-Click")
    expect(mail.header["List-Unsubscribe"].value).to match(%r{\A<http.+/job_alerts/.+/unsubscription>\z})
  end

  it "lists a part of many jobs and counts the rest" do
    stub_const("JobAlertMailer::MAX_LISTED_JOBS", 1)
    create_list(:job, 3)

    perform_enqueued_jobs { deliver }

    expect(ActionMailer::Base.deliveries.last.text_part.body.decoded).to include("And 2 more on the board")
  end
end
