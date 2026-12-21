class Astro::PhotoAlbumsImport
  EVENTS_FILE = "src/data/events.js"

  def initialize(astro: AstroData.new(root: AstroConfig.root_path))
    @astro = astro
  end

  def call
    photos_base_url = astro.read(EVENTS_FILE, export: "GCS_PHOTO_BASE")
    events = astro.read(EVENTS_FILE, export: "events")
    albums = astro.read(EVENTS_FILE, export: "photoAlbums").values.map.with_index do |entry, position|
      import(entry, astro_event: events[entry["eventId"]], photos_base_url:, position:)
    end
    PhotoAlbum.where.not(id: albums).destroy_all
    albums
  end

  private

  attr_reader :astro

  def import(entry, astro_event:, photos_base_url:, position:)
    album = PhotoAlbum.find_or_initialize_by(slug: entry["id"])
    date = astro_event && Date.parse(astro_event["date"])
    conference = Conference.find_by!(year: date.year) if astro_event&.dig("type") == "conference"
    album.update!(
      title: entry["title"],
      description: entry["description"],
      author: entry["author"],
      featured: entry["featured"].present?,
      photo_urls: entry["photos"].map { "#{photos_base_url}/#{entry["id"]}/#{it}" },
      position:,
      conference:,
      event: (Event.on_local_date(date) if date && !conference)
    )
    album
  end
end
