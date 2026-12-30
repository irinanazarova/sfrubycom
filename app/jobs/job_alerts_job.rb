class JobAlertsJob < ApplicationJob
  include RunLogged

  queue_as :default

  def perform
    alerts = JobAlert.all.to_a
    alerts.each { JobAlertEmailJob.perform_later(it) }
    self.run_comment = "Alerts to check: #{alerts.size}"
  end
end
