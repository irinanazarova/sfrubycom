class RecruiterSummaryEmailJob < ApplicationJob
  queue_as :default

  discard_on ActiveJob::DeserializationError

  def perform(recruiter)
    candidates = recruiter.take_new_candidates
    RecruiterMailer.with(recruiter:, candidates:).summary.deliver_later if candidates.any?
  end
end
