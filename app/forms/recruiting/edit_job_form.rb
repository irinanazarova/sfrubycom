module Recruiting
  class EditJobForm < JobForm
    attribute :job

    def initialize(...)
      super
      job.assign_attributes(listing)
      forget_old_posting if job.url_changed?
    end

    private

    def forget_old_posting
      job.gone_from_board_at = nil
      job.board_posting_id ||= Job.posting_id(job.url_was)
      job.board_posting_id = nil if leads_to_another_posting?
    end

    def leads_to_another_posting? = JobBoard.locate(job.url).present? && !job.url.to_s.include?(job.board_posting_id.to_s)
  end
end
