require "net/http"

class Slack::Webhook
  Error = Class.new(StandardError)

  TIMEOUT_SECONDS = 10
  TRANSPORT_ERRORS = [Net::OpenTimeout, Net::ReadTimeout, SocketError, SystemCallError, OpenSSL::SSL::SSLError].freeze

  def initialize(url:)
    @url = URI(url)
  rescue URI::InvalidURIError
    raise Error, "The Slack webhook URL is not valid"
  end

  def post(text)
    response = Net::HTTP.start(url.host, url.port, use_ssl: url.scheme == "https", open_timeout: TIMEOUT_SECONDS, read_timeout: TIMEOUT_SECONDS) do |http|
      http.post(url.request_uri, {text:, unfurl_links: false, unfurl_media: false}.to_json, "Content-Type" => "application/json")
    end
    raise Error, "Slack answered #{response.code}: #{response.body}" unless response.is_a?(Net::HTTPSuccess)
  rescue *TRANSPORT_ERRORS => error
    raise Error, "Slack is unreachable: #{error.class}: #{error.message}"
  end

  private

  attr_reader :url
end
