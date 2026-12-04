require "tempfile"

class Astro::StartupsImport
  CANCELLED = %w[corepilot].freeze
  VALUATION = /\A\$(?<amount>\d+(?:\.\d+)?)(?<unit>[MB])\z/
  USD_PER_UNIT = {"M" => 1_000_000, "B" => 1_000_000_000}.freeze

  def initialize(astro: AstroData.new(root: AstroConfig.root_path))
    @astro = astro
  end

  def call
    startups = astro.read("src/data/startups.js", export: "startups").values
    talks = astro.read("src/data/talks.js", export: "talks")

    startups.reject { CANCELLED.include?(it["id"]) }.map do |startup|
      import(startup, demo_youtube_id: talks.dig("#{startup["id"]}-demo", "youtubeId"))
    end
  end

  private

  attr_reader :astro

  def import(startup, demo_youtube_id:)
    company = Company.find_or_initialize_by(slug: Company.normalize_value_for(:slug, startup["id"]))
    company.update!(
      name: startup["name"],
      url: startup["url"],
      ruby_product: true,
      description: startup["description"],
      founded_year: startup["founded"],
      funding: startup["funding"],
      funding_url: startup["fundingUrl"],
      valuation_usd: usd(startup["valuation"]),
      valuation_url: startup["valuationUrl"],
      news: startup["news"],
      news_url: startup["newsUrl"],
      yc: startup["isYC"].present?,
      demo_youtube_id:
    )
    attach_logo(company, startup["logo"])
    company
  end

  def usd(valuation)
    return if valuation.blank?

    match = VALUATION.match(valuation) or raise ArgumentError, "Unknown valuation format: #{valuation}"
    (BigDecimal(match[:amount]) * USD_PER_UNIT.fetch(match[:unit])).to_i
  end

  def attach_logo(company, path)
    image = astro.public_image(path) or return
    return if company.logo.attached? && company.logo.filename == image.filename

    company.logo.attach(io: image.io, filename: image.filename)
  end
end
