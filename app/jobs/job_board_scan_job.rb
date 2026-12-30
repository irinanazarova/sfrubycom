class JobBoardScanJob < ApplicationJob
  include RunLogged

  queue_as :default

  def perform
    return self.run_comment = "The scan is turned off" unless JobBoardConfig.scan?

    scan = Job::BoardScan.new.call
    closed_links = Job::LinkCheck.new.call
    self.run_comment = [
      "New jobs proposed: #{scan.proposed.size}",
      "Live jobs whose posting is gone: #{scan.gone.size + closed_links.size}",
      "Waiting for approval: #{Job.pending_review.count}",
      ("No answer from #{scan.failed_boards.map(&:url).join(", ")}" if scan.failed_boards.any?)
    ].compact.join(". ")
    JobReviewJob.enqueue_daily_batch
  end
end
