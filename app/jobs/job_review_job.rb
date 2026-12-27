class JobReviewJob < ApplicationJob
  include RunLogged

  queue_as :default
  limits_concurrency key: ->(job) { job.company }, duration: 15.minutes
  retry_on RubyLLM::RateLimitError, RubyLLM::OverloadedError, RubyLLM::ServerError, RubyLLM::ServiceUnavailableError, RubyLLM::ConnectionError,
    wait: :polynomially_longer, attempts: 3
  discard_on ActiveJob::DeserializationError

  def self.enqueue_daily_batch
    return unless JobBoardConfig.review?

    reviews_left_today = JobBoardConfig.review_daily_limit - Job.review_attempted_since(Time.current.beginning_of_day).count
    Job.awaiting_review.least_recently_attempted_first.limit(reviews_left_today.clamp(0..)).each { perform_later(it) }
  end

  def perform(job)
    posting = "#{job.company.name}: #{job.title}"
    return self.run_comment = "#{posting}. Skipped: the review is off or the job needs none" unless JobBoardConfig.review? && job.awaiting_review?

    self.run_comment = posting
    job.update!(review_attempted_at: Time.current)
    JobReviewAgent.review!(job)
    self.run_comment = "#{posting}. #{outcome(job)}"
  end

  private

  def outcome(job)
    return "No suggestion saved: an organizer decided meanwhile" unless job.pending_review?
    return "No suggestion: the board did not answer or the posting has no text" unless job.suggested_decision?

    "Suggests to #{job.suggested_decision}: #{job.suggested_reason}"
  end
end
