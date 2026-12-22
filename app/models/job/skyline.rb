class Job::Skyline
  Building = Data.define(:company_slug, :company_name, :roles_count, :entry_level_roles_count)

  def initialize(jobs)
    @jobs = jobs.to_a
  end

  def buildings
    @buildings ||= jobs.group_by(&:company).map { |company, roles|
      Building.new(company_slug: company.slug, company_name: company.name, roles_count: roles.size, entry_level_roles_count: roles.count(&:entry_level?))
    }.sort_by { [-it.roles_count, it.company_name.downcase] }
  end

  def any? = jobs.any?

  def roles_count = jobs.size

  def companies_count = buildings.size

  private

  attr_reader :jobs
end
