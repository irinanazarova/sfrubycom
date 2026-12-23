class RecruiterSummaryEmailJob < ApplicationJob
  queue_as :default

  discard_on ActiveJob::DeserializationError

  def perform(recruiter)
    candidate_ids = recruiter.take_new_candidate_ids
    RecruiterMailer.with(recruiter:, candidate_ids:).summary.deliver_later if candidate_ids.any?
  end
end
