require "net/http"

class JobBoards::Reader
  TIMEOUT_SECONDS = 20
  REMOTE = "Remote"
  TRANSPORT_ERRORS = [Net::OpenTimeout, Net::ReadTimeout, Net::HTTPBadResponse, SocketError, SystemCallError, IOError, Zlib::Error, OpenSSL::SSL::SSLError, JSON::ParserError].freeze
  HTML_TAG = /<[^>]+>/

  def self.postings(org) = new(org).postings

  def initialize(org)
    @org = org
  end

  def postings
    data = get_json(api_url)
    read(data).select(&:complete?) if readable?(data)
  end

  private

  attr_reader :org

  def get_json(url)
    uri = URI(url)
    response = Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: TIMEOUT_SECONDS, read_timeout: TIMEOUT_SECONDS) do |http|
      http.get(uri.request_uri, "accept" => "application/json")
    end
    JSON.parse(response.body) if response.is_a?(Net::HTTPSuccess)
  rescue *TRANSPORT_ERRORS
    nil
  end

  def plain_text(escaped_html) = CGI.unescapeHTML(CGI.unescapeHTML(escaped_html.to_s).gsub(HTML_TAG, " "))

  def readable?(data) = data.is_a?(Hash) && data["jobs"].is_a?(Array)

  def date(timestamp) = (Time.zone.parse(timestamp)&.to_date if timestamp.present?)

  def places(*parts) = parts.flatten.compact_blank.map(&:strip).uniq.join(", ")
end
