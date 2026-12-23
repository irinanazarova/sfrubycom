class RecruiterSummariesJob < ApplicationJob
  queue_as :default

  def perform
    Recruiter.find_each { RecruiterSummaryEmailJob.perform_later(it) if it.summary_due?(ProductEvent.today) }
  end
end
