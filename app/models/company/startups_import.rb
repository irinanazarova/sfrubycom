require "tempfile"

class Company::StartupsImport
  CANCELLED = %w[corepilot].freeze
  VALUATION = /\A\$(?<amount>\d+(?:\.\d+)?)(?<unit>[MB])\z/
  USD_PER_UNIT = {"M" => 1_000_000, "B" => 1_000_000_000}.freeze
  SVG_RASTER_SCALE = 4

  def initialize(astro: AstroData.new)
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
      startup: true,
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
    file = astro.public_file(path)
    filename = svg?(file) ? "#{file.basename(".svg")}.png" : file.basename.to_s
    return if company.startup_logo.attached? && company.startup_logo.filename == filename

    company.startup_logo.attach(io: raster(file), filename:)
  end

  def raster(file)
    return file.open unless svg?(file)

    png = Tempfile.new(["logo", ".png"])
    system("vips", "copy", "#{file}[scale=#{SVG_RASTER_SCALE}]", png.path, exception: true)
    png
  end

  def svg?(file) = file.extname == ".svg"
end
