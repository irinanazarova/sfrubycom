module Recruiting
  class JobForm < ApplicationForm
    LISTING_FIELDS = %i[title location employment_type salary description url tracking_query ruby_requirement].freeze

    attribute :recruiter
    attribute :listing, default: -> { {} }

    validate :job_acceptable

    private

    def company = recruiter.company

    def submit! = job.save_with_revision(user: recruiter.user)

    def job_acceptable
      job.valid?
      add_job_errors
      errors.merge!(job.errors)
    end

    def add_job_errors
      job.errors.add(:url, :elsewhere) if job.url.present? && job.url_changed? && !company.owns_posting_url?(job.url)
    end
  end
end
