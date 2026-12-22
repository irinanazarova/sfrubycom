Person::SocialLink = Data.define(:platform, :url, :host)

class Person::SocialLink
  PLATFORM_HOSTS = {
    "x" => /(?:\A|\.)(?:x|twitter)\.com\z/,
    "linkedin" => /(?:\A|\.)linkedin\.com\z/,
    "bluesky" => /(?:\A|\.)bsky\.app\z/,
    "youtube" => /(?:\A|\.)(?:youtube\.com|youtu\.be)\z/,
    "substack" => /(?:\A|\.)substack\.com\z/,
    "github" => /(?:\A|\.)github\.com\z/
  }.freeze
  SEPARATORS = /[\s,;]+/
  TRAILING_PUNCTUATION = /[.,;]+\z/

  def self.parse(socials)
    Array(socials).flat_map { it.to_s.split(SEPARATORS) }
      .map { it.sub(TRAILING_PUNCTUATION, "") }.compact_blank
      .map { it.match?(%r{\Ahttps?://}i) ? it : "https://#{it}" }
      .filter_map { from_url(it) }
      .uniq { it.url.delete_suffix("/").downcase }
  end

  def self.from_url(url)
    host = URI.parse(url).host&.delete_prefix("www.").presence or return
    new(platform: PLATFORM_HOSTS.find { |_, pattern| pattern.match?(host) }&.first, url:, host:)
  rescue URI::InvalidURIError
    nil
  end

  def known_platform? = platform.present?
end
