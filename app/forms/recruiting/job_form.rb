module Recruiting
  class JobForm < ApplicationForm
    LISTING_FIELDS = %i[title location employment_type salary description url tracking_query ruby_requirement].freeze

    attribute :recruiter
    attribute :listing, default: -> { {} }

    validate :validate_job

    private

    def company = recruiter.company

    def submit! = job.save_with_revision(user: recruiter.user)

    def validate_job
      job.valid?
      add_job_errors
      errors.merge!(job.errors)
    end

    def add_job_errors
      return if job.url.blank?

      job.errors.add(:url, :elsewhere) if job.url_changed? && !company.may_post_from?(job.url)
      job.errors.add(:url, :on_board_already) if (job.url_changed? || job.status_changed?) && posting_on_board?
    end

    def posting_on_board? = Job.listed.of_posting(job.url).where.not(id: job.id).exists?
  end
end
