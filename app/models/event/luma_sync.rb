class Event::LumaSync
  LOGGED_EVENT_LENGTH = 200
  HOST_MARKER = /\s(?:@|at|by|with)\s/
  HOST_SUFFIX = /\s+HQ\z/i
  KIND_PATTERNS = {
    "workshop" => /workshop|rails girls/i,
    "hackathon" => /hack/i,
    "meetup" => /meetup|\ASF Ruby (?:in|presents)\b/i,
    "social" => /dinner|after ?party|happy hour|wrapped|gather/i
  }.freeze

  def initialize(client: Luma::Client.new(api_key: LumaConfig.api_key, calendar_id: LumaConfig.calendar_id, api_host: LumaConfig.api_host))
    @client = client
  end

  def call
    conferences = Conference.all.index_by(&:luma_url)
    client.events.filter_map do |luma|
      Rails.error.handle(context: {luma_event: luma.inspect.truncate(LOGGED_EVENT_LENGTH)}) do
        conference = conferences[luma["url"]]
        next sync(luma) unless conference

        conference.update!(luma_id: luma.fetch("api_id"))
        nil
      end
    end
  end

  private

  attr_reader :client

  def sync(luma)
    event = Event.find_or_initialize_by(luma_id: luma.fetch("api_id"))
    event.assign_attributes(luma_attributes(luma))
    event.kind ||= kind_for(event.name)
    event.host_company ||= host_for(event, luma.dig("geo_address_json", "address"))
    event.conference ||= conference_for(event)
    event.save!
    event
  end

  def luma_attributes(luma)
    address = luma["geo_address_json"].to_h
    {
      luma_url: luma.fetch("url"),
      name: luma.fetch("name"),
      starts_at: luma.fetch("start_at"),
      ends_at: luma.fetch("end_at"),
      time_zone: luma.fetch("timezone"),
      venue: address["description"].presence || address["address"],
      address: address["full_address"],
      cover_url: luma["cover_url"].to_s[Event::HTTPS_URL],
      registration_open: luma["registration_open"] == true,
      spots_remaining: (luma["spots_remaining"].clamp(0..) if luma["spots_remaining"].is_a?(Integer))
    }
  end

  def kind_for(name) = KIND_PATTERNS.find { |_, pattern| pattern.match?(name) }&.first || "community"

  def host_for(event, address_line)
    named_host = event.name.split(HOST_MARKER).drop(1).last&.sub(HOST_SUFFIX, "")
    [named_host, event.venue, address_line].lazy.filter_map { Company.identify(it) }.first
  end

  def conference_for(event)
    date = event.local_date
    Conference.find_by(starts_on: ..date, ends_on: date..)
  end
end
