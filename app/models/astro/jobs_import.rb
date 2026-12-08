class Astro::JobsImport
  GROWTH_STAGE_BY_LABEL = {"Seed" => "seed", "Early-stage" => "early", "Growth" => "growth", "Public / Large" => "large"}.freeze

  def initialize(astro: AstroData.new(root: AstroConfig.root_path))
    @astro = astro
  end

  def call
    @sponsors = astro.read("src/data/sponsors.js", export: "sponsors")
    @startups = astro.read("src/data/startups.js", export: "startups")
    @company_meta = astro.read("src/utils/jobFacets.js", export: "COMPANY_META")

    jobs = astro.read("src/data/jobs.js", export: "jobs").values.map { import(it) }
    Job.where.not(id: jobs).destroy_all
    jobs
  end

  private

  attr_reader :astro, :sponsors, :startups, :company_meta

  def import(entry)
    job = Job.find_or_initialize_by(slug: entry["id"])
    job.update!(
      company: company_for(entry),
      title: entry["title"],
      location: entry["location"],
      employment_type: entry["type"],
      salary: entry["salary"],
      description: entry["description"],
      chips: entry["chips"].to_a,
      url: entry["url"],
      posted_on: entry["postedDate"],
      entry_level: entry["entryLevel"],
      featured: entry["featured"] == true
    )
    job
  end

  def company_for(entry)
    company_key = entry["sponsorId"] || entry["startupId"] || entry["companyId"]
    listing = sponsors[entry["sponsorId"]] || startups[entry["startupId"]] || {}
    name = listing["name"] || entry["companyName"] || company_key
    company = Company.identify(name) || Company.find_or_initialize_by(slug: company_key || name.parameterize)
    meta = company_meta.fetch(company_key.to_s, {})
    company.update!(name: company.name.presence || name, industry: company.industry.presence || meta["industry"],
      growth_stage: company.growth_stage.presence || GROWTH_STAGE_BY_LABEL[meta["stage"]])
    attach_logo(company, listing["logo"] || entry["companyLogo"])
    company
  end

  def attach_logo(company, path)
    return if company.logo.attached? || path.blank?

    image = astro.public_image(path) or return
    company.logo.attach(io: image.io, filename: image.filename)
  end
end
