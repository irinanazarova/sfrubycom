class JobBoardScanJob < ApplicationJob
  queue_as :default

  def perform
    return unless JobBoardConfig.scan?

    result = Job::BoardScan.new.call
    Rails.logger.info("Job board scan: #{result.proposed.size} proposed, #{result.gone.size} gone, no answer from #{result.failed_boards.map(&:url).join(", ").presence || "none"}")
    Rails.logger.info("Job link check: #{Job::LinkCheck.new.call.size} gone")
    JobReviewJob.enqueue_daily_batch
  end
end
