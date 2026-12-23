class Job::Shortlist
  JOBS_PER_LIST = 4

  def initialize(jobs)
    @entry_level_jobs, @experienced_jobs = jobs.partition(&:entry_level?)
  end

  def any? = experienced.any? || entry_level.any?

  def experienced = one_per_company(experienced_jobs)

  def entry_level = one_per_company(entry_level_jobs)

  private

  attr_reader :entry_level_jobs, :experienced_jobs

  def one_per_company(jobs) = jobs.uniq(&:company).first(JOBS_PER_LIST)
end
