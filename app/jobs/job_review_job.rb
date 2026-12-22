class JobReviewJob < ApplicationJob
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
    return unless JobBoardConfig.review? && job.awaiting_review?

    job.update!(review_attempted_at: Time.current)
    JobReviewAgent.review!(job)
  end
end
