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

    def job_off_the_board
      company.jobs.of_posting(listing[:url]).find { !it.listed? } if listing[:url].present?
    end

    def add_job_errors
      super
      job.errors.add(:ruby_requirement, :blank) if job.ruby_requirement.blank?
    end
  end
end
