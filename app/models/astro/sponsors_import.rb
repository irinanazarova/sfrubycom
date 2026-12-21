class Astro::SponsorsImport
  NOT_JOB_BOARD_TIERS_2026 = ["Community Sponsor", "Travel Sponsors", "Media Sponsors"].freeze
  JOB_BOARD_BENEFIT = /job board posting/i
  HEADING_TONES = {"ruby" => "accent", "indigo" => "community", "grass" => "emerald", "gray" => "muted"}.freeze
  HEADING_COLOR_CLASS = /\Atext-(?<color>[a-z]+)-\d+\z/
  SPONSOR_NAME_FIXES_2025 = {"intercom" => "Intercom"}.freeze
  ORGANIZERS_TIER = "Organizers"
  ORGANIZERS_LOGO_ON_DARK = "/images/logo_evilmartians_horizontal.png"
  NAME_WITH_EMOJI = /\A(?<name>.*?)\s*(?<emoji>\p{Extended_Pictographic}\uFE0F?)?\z/
  DOLLAR_PRICE = /\A\$(?<dollars>[\d,]+)\z/
  CUSTOM_PRICE = "Special"

  Result = Data.define(:tiers, :packages)

  def initialize(astro: AstroData.new(root: AstroConfig.root_path))
    @astro = astro
  end

  def call = Result.new(tiers: tiers_2025 + tiers_2026 + tiers_2027, packages: packages_2025 + packages_2026 + packages_2027)

  private

  attr_reader :astro

  def tiers_2025
    conference = Conference.find_by(year: 2025) or return []
    sponsors = astro.read("src/data/sponsors.js", export: "sponsors").map { |id, sponsor| sponsor.merge("name" => SPONSOR_NAME_FIXES_2025.fetch(id, sponsor["name"])) }

    tiers = sponsors.group_by { it["tier"] }.each_with_index.map do |(name, tier_sponsors), position|
      save_tier(conference, name, position:, job_board: false, sponsors: tier_sponsors)
    end
    destroy_tiers_except(conference, tiers)
  end

  def tiers_2026
    conference = Conference.find_by(year: 2026) or return []
    tiers = [astro.read("src/data/sponsors.js", export: "conference2026OrganizerTier")] + astro.read("src/data/sponsors.js", export: "conference2026SponsorTiers")

    saved_tiers = tiers.each_with_index.map do |tier, position|
      organizers = tier["tier"] == ORGANIZERS_TIER
      sponsors = organizers ? tier["sponsors"].map { it.reverse_merge("tickerLogo" => ORGANIZERS_LOGO_ON_DARK) } : tier["sponsors"]
      save_tier(conference, tier["tier"], position:, job_board: !organizers && NOT_JOB_BOARD_TIERS_2026.exclude?(tier["tier"]), sponsors:,
        organizers:, logo_size: tier.fetch("size"), heading_tone: HEADING_TONES.fetch(tier.fetch("headingClass")[HEADING_COLOR_CLASS, :color]), shares_row: tier["shareRow"].present?)
    end
    destroy_tiers_except(conference, saved_tiers)
  end

  def tiers_2027
    conference = Conference.find_by(year: 2027) or return []
    sponsors = astro.read("src/data/sponsor-tiers-2027.js", export: "sponsors2027")

    tiers = astro.read("src/data/sponsor-tiers-2027.js", export: "sponsorTiers2027").each_with_index.map do |tier, position|
      job_board = tier["benefits"].any? { JOB_BOARD_BENEFIT.match?(it) }
      save_tier(conference, tier["name"], position:, job_board:, sponsors: sponsors.select { it["tier"] == tier["name"] })
    end
    destroy_tiers_except(conference, tiers)
  end

  def packages_2025
    packages = astro.read("src/data/sponsors.js", export: "sponsorTiers").map do |tier|
      name_parts = tier["name"].match(NAME_WITH_EMOJI)
      tier.merge("name" => name_parts[:name], "emoji" => name_parts[:emoji], "paymentLink" => tier["stripelink"])
    end
    save_packages(2025, packages)
  end

  def packages_2026 = save_packages(2026, astro.read("src/data/sponsor-tiers-2026.js", export: "sponsorTiers2026"))

  def packages_2027 = save_packages(2027, astro.read("src/data/sponsor-tiers-2027.js", export: "sponsorTiers2027"))

  def save_tier(conference, name, position:, job_board:, sponsors:, **wall_display)
    tier = conference.sponsor_tiers.find_or_initialize_by(name:)
    tier.update!(position:, job_board:, **wall_display)
    companies = sponsors.each_with_index.map do |sponsor, sponsor_position|
      company = save_company(sponsor)
      tier.sponsorships.find_or_initialize_by(company:).update!(position: sponsor_position)
      company
    end
    tier.sponsorships.where.not(company: companies).delete_all
    tier
  end

  def destroy_tiers_except(conference, tiers)
    conference.sponsor_tiers.where.not(id: tiers).destroy_all
    tiers
  end

  def save_company(sponsor)
    company = Company.identify(sponsor["name"]) || Company.find_or_initialize_by(slug: sponsor["name"].parameterize)
    company.update!(name: company.name.presence || sponsor["name"], url: company.url.presence || sponsor["url"],
      logo_shape: company.logo_shape || logo_shape(sponsor))
    attach_image(company.logo, sponsor["logo"])
    attach_image(company.logo_on_dark, sponsor["tickerLogo"])
    company
  end

  def logo_shape(sponsor)
    if sponsor["wideLockup"]
      "wide"
    elsif sponsor["tallLockup"]
      "tall"
    end
  end

  def attach_image(attachment, path)
    return if attachment.attached? || path.blank?

    image = astro.public_image(path) or return
    attachment.attach(io: image.io, filename: image.filename)
  end

  def price_usd(price)
    return if price.nil? || price == CUSTOM_PRICE

    price[DOLLAR_PRICE, :dollars]&.delete(",")&.to_i or raise ArgumentError, "Unknown sponsor package price #{price.inspect}"
  end

  def save_packages(year, packages)
    conference = Conference.find_by(year:) or return []

    saved = packages.each_with_index.map do |package, position|
      conference.sponsor_packages.find_or_initialize_by(name: package["name"]).tap do
        it.update!(emoji: package["emoji"], price_usd: price_usd(package["price"]), price_label: package["priceLabel"], contact_label: package["cta"], payment_url: package["paymentLink"],
          summary: package["description"], badge: package["label"], featured: package["featured"].present?, benefits: package["benefits"], position:,
          slots: package["available"], slots_claimed: package["claimed"] || 0, on_sale: package["active"] != false)
      end
    end
    conference.sponsor_packages.where.not(id: saved).destroy_all
    saved
  end
end
