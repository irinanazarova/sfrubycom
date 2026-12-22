require "net/http"

class JobBoards::Reader
  TIMEOUT_SECONDS = 20
  REMOTE = "Remote"
  TRANSPORT_ERRORS = [Net::OpenTimeout, Net::ReadTimeout, Net::HTTPBadResponse, SocketError, SystemCallError, IOError, Zlib::Error, OpenSSL::SSL::SSLError, JSON::ParserError].freeze
  GONE = [Net::HTTPNotFound, Net::HTTPGone].freeze
  HTML_TAG = /<[^>]+>/

  def self.postings(org) = new(org).postings

  def initialize(org)
    @org = org
  end

  def postings
    response = get(api_url)
    return [] if GONE.any? { it === response }

    data = JSON.parse(response.body) if response.is_a?(Net::HTTPSuccess)
    read(data).select(&:complete?) if readable?(data)
  rescue *TRANSPORT_ERRORS
    nil
  end

  private

  attr_reader :org

  def get(url)
    uri = URI(url)
    Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: TIMEOUT_SECONDS, read_timeout: TIMEOUT_SECONDS) do |http|
      http.get(uri.request_uri, "accept" => "application/json")
    end
  end

  def plain_text(escaped_html) = CGI.unescapeHTML(CGI.unescapeHTML(escaped_html.to_s).gsub(HTML_TAG, " "))

  def readable?(data) = data.is_a?(Hash) && data["jobs"].is_a?(Array)

  def date(timestamp) = (Time.zone.parse(timestamp)&.to_date if timestamp.present?)

  def places(*parts) = parts.flatten.compact_blank.map(&:strip).uniq.join(", ")
end
