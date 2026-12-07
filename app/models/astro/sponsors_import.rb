class Astro::SponsorsImport
  NOT_JOB_BOARD_TIERS_2026 = ["Community Sponsor", "Travel Sponsors", "Media Sponsors"].freeze
  JOB_BOARD_BENEFIT = /job board posting/i

  def initialize(astro: AstroData.new(root: AstroConfig.root_path))
    @astro = astro
  end

  def call = tiers_2026 + tiers_2027

  private

  attr_reader :astro

  def tiers_2026
    conference = Conference.find_by(year: 2026) or return []

    astro.read("src/data/sponsors.js", export: "conference2026SponsorTiers").each_with_index.map do |tier, position|
      save_tier(conference, tier["tier"], position:, job_board: NOT_JOB_BOARD_TIERS_2026.exclude?(tier["tier"]), sponsors: tier["sponsors"])
    end
  end

  def tiers_2027
    conference = Conference.find_by(year: 2027) or return []
    sponsors = astro.read("src/data/sponsor-tiers-2027.js", export: "sponsors2027")

    astro.read("src/data/sponsor-tiers-2027.js", export: "sponsorTiers2027").each_with_index.map do |tier, position|
      job_board = tier["benefits"].any? { JOB_BOARD_BENEFIT.match?(it) }
      save_tier(conference, tier["name"], position:, job_board:, sponsors: sponsors.select { it["tier"] == tier["name"] })
    end
  end

  def save_tier(conference, name, position:, job_board:, sponsors:)
    tier = conference.sponsor_tiers.find_or_initialize_by(name:)
    tier.update!(position:, job_board:)
    companies = sponsors.each_with_index.map do |sponsor, sponsor_position|
      company = save_company(sponsor)
      tier.sponsorships.find_or_initialize_by(company:).update!(position: sponsor_position)
      company
    end
    tier.sponsorships.where.not(company: companies).delete_all
    tier
  end

  def save_company(sponsor)
    company = Company.identify(sponsor["name"]) || Company.find_or_initialize_by(slug: sponsor["name"].parameterize)
    company.update!(name: company.name.presence || sponsor["name"], url: company.url.presence || sponsor["url"])
    attach_logo(company, sponsor["logo"])
    company
  end

  def attach_logo(company, path)
    return if company.logo.attached? || path.blank?

    image = astro.public_image(path) or return
    company.logo.attach(io: image.io, filename: image.filename)
  end
end
