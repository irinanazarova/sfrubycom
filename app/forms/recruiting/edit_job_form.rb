module Recruiting
  class EditJobForm < JobForm
    attribute :job

    private

    def job_acceptable
      job.assign_attributes(listing)
      job.assign_attributes(board_posting_id: nil, gone_from_board_at: nil) if job.url_changed?
      super
    end
  end
end
