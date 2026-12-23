module Recruiting
  class AddJobForm < JobForm
    def job
      @job ||= (job_off_the_board || company.jobs.new).tap do |job|
        job.assign_attributes(listing)
        job.assign_status("live", posted_on: Date.current)
        job.slug ||= Job.unused_slug("#{job.title.to_s.parameterize}-#{company.slug}")
      end
    end

    private

    def submit!
      super
      RecruiterMailer.with(recruiter:, job:).job_added.deliver_later
      job
    end

    def known_jobs = @known_jobs ||= Job.of_posting(listing[:url]).to_a

    def job_off_the_board = known_jobs.find { it.company == company && !it.listed? }

    def add_job_errors
      super
      job.errors.add(:url, :on_board_already) if known_jobs.any? { it != job && it.listed? }
      job.errors.add(:ruby_requirement, :blank) if job.ruby_requirement.blank?
    end
  end
end
