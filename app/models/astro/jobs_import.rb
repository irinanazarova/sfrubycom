class Astro::JobsImport
  GROWTH_STAGE_BY_LABEL = {"Seed" => "seed", "Early-stage" => "early", "Growth" => "growth", "Public / Large" => "large"}.freeze
  JOBS_FILE = "src/data/jobs.js"
  JOB_BOARD_COMPANY_SLUG = %r{(?:greenhouse\.io|ashbyhq\.com|lever\.co)/([^/?#]+)}

  def initialize(astro: AstroData.new(root: AstroConfig.root_path))
    @astro = astro
  end

  def call
    @sponsors = astro.read("src/data/sponsors.js", export: "sponsors")
    @startups = astro.read("src/data/startups.js", export: "startups")
    @company_meta = astro.read("src/utils/jobFacets.js", export: "COMPANY_META")

    live_jobs = astro.read(JOBS_FILE, export: "jobs").values.map { import(it) }
    @taken_slugs = live_jobs.map(&:slug).to_set
    @taken_urls = live_jobs.map(&:url).to_set
    jobs = live_jobs + Astro::JobComments.new(astro.source(JOBS_FILE)).entries.filter_map { import_comment(it) }
    Job.where.not(id: jobs).where.not(status: "pending_review").destroy_all
    jobs
  end

  private

  attr_reader :astro, :sponsors, :startups, :company_meta, :taken_slugs, :taken_urls

  def import(entry)
    job = Job.find_or_initialize_by(slug: entry["id"])
    job.assign_attributes(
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
    job.approve!
    job
  end

  def import_comment(entry)
    return if taken_urls.include?(entry.url) || taken_slugs.include?(entry.slug)

    slug = entry.slug || unused_slug(entry.slug_base)
    taken_slugs << slug
    taken_urls << entry.url
    job = Job.find_or_initialize_by(slug:)
    job.assign_attributes(title: entry.title, url: entry.url, posted_on: entry.posted_on, description: entry.description)
    if entry.held?
      job.company = Company.identify_or_create!(entry.company_name)
      job.hold!(reason: entry.reason)
    else
      job.company = archived_company(entry)
      job.archive!(reason: entry.reason, at: entry.archived_on&.in_time_zone(AppConfig.time_zone))
    end
    job
  end

  def unused_slug(base)
    (1..).lazy.map { (it == 1) ? base : "#{base}-#{it}" }.find { !taken_slugs.include?(it) }
  end

  def archived_company(entry)
    listing = sponsors[entry.listing_attributes["sponsorId"]] || startups[entry.listing_attributes["startupId"]] || {}
    name = listing["name"] || entry.company_name
    return job_board_company(entry.url) if name.blank?

    Company.identify(name) || job_board_company(entry.url) || Company.identify_or_create!(name)
  end

  def job_board_company(url) = Company.identify(url[JOB_BOARD_COMPANY_SLUG, 1])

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
