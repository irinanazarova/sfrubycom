class Astro::CrewImport
  def initialize(astro: AstroData.new(root: AstroConfig.root_path))
    @astro = astro
  end

  def call
    conference = Conference.find_by(year: 2026) or return []
    crew = astro.read("src/content/crew-2026.json", export: "default")

    members = Conference::CrewMember::ROLES.flat_map do |role|
      crew["#{role}s"].to_a.map { save_member(conference, role, it) }
    end
    conference.crew_members.where.not(id: members).destroy_all
    members
  end

  private

  attr_reader :astro

  def save_member(conference, role, entry)
    person = Person.create_with(name: entry["name"]).find_or_create_by!(slug: entry["name"].parameterize)
    conference.crew_members.find_or_initialize_by(person:).tap do |member|
      member.update!(role:, cloud_card_url: entry["url"])
      attach_sprite(member, entry["image"])
    end
  end

  def attach_sprite(member, path)
    return if member.sprite.attached? || path.blank?

    image = astro.public_image(path) or return
    member.sprite.attach(io: image.io, filename: image.filename)
  end
end
