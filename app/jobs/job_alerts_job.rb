class JobAlertsJob < ApplicationJob
  queue_as :default

  def perform
    JobAlert.find_each { JobAlertEmailJob.perform_later(it) }
  end
end
