module YoutubeUrl
  SHORT_HOST = "youtu.be"
  HOSTS = %w[youtube.com www.youtube.com m.youtube.com].freeze
  ID = /\A[\w-]{11}\z/

  def self.parse(url)
    uri = URI.parse(url)
    query = Rack::Utils.parse_query(uri.query)
    youtube_id = (uri.host == SHORT_HOST) ? uri.path.delete_prefix("/") : (query["v"] if HOSTS.include?(uri.host))
    [youtube_id, query["t"].to_i] if ID.match?(youtube_id.to_s)
  rescue URI::InvalidURIError
    nil
  end
end
