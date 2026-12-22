class Astro::TeamsImport
  CONFERENCE_YEAR = 2026

  def initialize(astro: AstroData.new(root: AstroConfig.root_path))
    @astro = astro
  end

  def call
    conference = Conference.find_by(year: CONFERENCE_YEAR) or return []
    Astro::CompanyAliases.new.call

    teams = astro.read("src/content/attending-companies.json", export: "default").fetch("companies").map { save_team(conference, it) }
    conference.teams.where.not(id: teams).destroy_all
    teams
  end

  private

  attr_reader :astro

  def save_team(conference, entry)
    team = conference.teams.find_or_initialize_by(company: Company.identify_or_create!(entry["name"]))
    Conference::Team.transaction do
      team.update!(attendees_count: entry["count"])
      cards = entry["characters"].each_with_index.map { |character, position| save_card(team, character, position:) }
      team.cloud_cards.where.not(id: cards).destroy_all
    end
    team
  end

  def save_card(team, character, position:)
    card = team.cloud_cards.find_or_initialize_by(url: character["url"])
    card.update!(person_name: character["name"], position:)
    attach_sprite(card, character["image"])
    card
  end

  def attach_sprite(card, path)
    return if card.sprite.attached?

    image = astro.public_image(path) or return
    card.sprite.attach(io: image.io, filename: image.filename)
  end
end
