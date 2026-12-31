class Job::Shortlist
  JOBS_PER_LIST = 2

  def initialize(jobs)
    @jobs = jobs.to_a
    @entry_level_jobs, @experienced_jobs = @jobs.partition(&:entry_level?)
  end

  def any? = jobs.any?

  def experienced = one_per_company(experienced_jobs)

  def entry_level = one_per_company(entry_level_jobs)

  def roles_count = jobs.size

  def companies_count = jobs.uniq(&:company).size

  private

  attr_reader :jobs, :entry_level_jobs, :experienced_jobs

  def one_per_company(candidates) = candidates.uniq(&:company).first(JOBS_PER_LIST)
end
