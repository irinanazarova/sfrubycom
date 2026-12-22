module YoutubeUrl
  SHORT_HOST = "youtu.be"
  HOSTS = %w[youtube.com www.youtube.com m.youtube.com].freeze
  LIVE_PATH = "/live/"
  ID = /\A[\w-]{11}\z/
  START = /\A(?:(?<hours>\d+)h)?(?:(?<minutes>\d+)m)?(?:(?<seconds>\d+)s?)?\z/

  Location = Data.define(:youtube_id, :start_second)

  class << self
    def parse(url)
      uri = URI.parse(url)
      query = Rack::Utils.parse_query(uri.query).transform_values { Array(it).last }
      youtube_id = youtube_id_in(uri, query)
      Location.new(youtube_id:, start_second: start_second(query["t"])) if ID.match?(youtube_id.to_s)
    rescue URI::InvalidURIError
      nil
    end

    private

    def youtube_id_in(uri, query)
      return uri.path.delete_prefix("/") if uri.host == SHORT_HOST
      return unless HOSTS.include?(uri.host)

      uri.path.start_with?(LIVE_PATH) ? uri.path.delete_prefix(LIVE_PATH) : query["v"]
    end

    def start_second(time)
      start = START.match(time.to_s)
      return 0 unless start

      start[:hours].to_i.hours.in_seconds + start[:minutes].to_i.minutes.in_seconds + start[:seconds].to_i
    end
  end
end
