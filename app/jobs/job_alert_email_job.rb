class JobAlertEmailJob < ApplicationJob
  queue_as :default

  discard_on ActiveJob::DeserializationError

  def perform(alert)
    jobs = alert.take_new_jobs
    JobAlertMailer.with(user: alert.user, alert:, jobs:).new_jobs.deliver_later if jobs.any?
  end
end
