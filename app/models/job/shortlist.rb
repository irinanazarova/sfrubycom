class Job::Shortlist
  SIZE = 4

  def initialize(jobs)
    @entry_level_jobs, @other_jobs = jobs.sort_by { [-it.posted_on.jd, it.id] }.partition(&:entry_level?)
  end

  def any? = newest.any? || entry_level.any?

  def newest = one_per_company(other_jobs)

  def entry_level = one_per_company(entry_level_jobs)

  private

  attr_reader :entry_level_jobs, :other_jobs

  def one_per_company(jobs) = jobs.uniq(&:company_id).first(SIZE)
end
