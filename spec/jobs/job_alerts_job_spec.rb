require "rails_helper"

describe JobAlertsJob do
  it "queues an email check for each alert and records how many" do
    alerts = create_list(:job_alert, 2)

    described_class.perform_now

    alerts.each { expect(JobAlertEmailJob).to have_been_enqueued.with(it) }
    expect(BotRun.sole).to have_attributes(bot: "job_alerts", status: "succeeded", comment: "Alerts to check: 2")
  end
end
