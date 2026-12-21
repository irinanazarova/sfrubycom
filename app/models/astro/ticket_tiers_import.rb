class Astro::TicketTiersImport
  ON_SALE_STATE = "live"
  EARLY_BIRD_CLOSES_FORMAT = "%b %d %Y"

  def initialize(astro: AstroData.new(root: AstroConfig.root_path))
    @astro = astro
  end

  def call = [*tiers_2026, *tiers_2027]

  private

  attr_reader :astro

  def tiers_2026
    conference = Conference.find_by(year: 2026) or return []

    tiers = astro.read("src/data/conference-2026.js", export: "ticketTiers").map do |tier|
      {name: tier["name"], price_usd: tier["price"], on_sale: tier["state"] == ON_SALE_STATE,
       ends_on: tier["closesOn"]&.then { Time.iso8601(it).in_time_zone(conference.time_zone).to_date }}
    end
    save_tiers(conference, tiers)
  end

  def tiers_2027
    conference = Conference.find_by(year: 2027) or return []

    early_bird = astro.read("src/data/conference-2027.js", export: "EARLY_BIRD_2027")
    save_tiers(conference, [{name: early_bird["name"], price_usd: early_bird["price"], on_sale: true,
                             ends_on: Date.strptime("#{early_bird["closes"]} #{conference.year}", EARLY_BIRD_CLOSES_FORMAT)}])
  end

  def save_tiers(conference, tiers)
    saved = tiers.each_with_index.map do |attributes, position|
      conference.ticket_tiers.find_or_initialize_by(name: attributes[:name]).tap { it.update!(**attributes, position:) }
    end
    conference.ticket_tiers.where.not(id: saved).destroy_all
    saved
  end
end
