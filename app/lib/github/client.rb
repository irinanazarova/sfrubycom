require "net/http"

class Github::Client
  Error = Class.new(StandardError)
  Unauthorized = Class.new(Error)

  API_HOST = "api.github.com"
  API_VERSION = "2022-11-28"
  TIMEOUT_SECONDS = 5
  TRANSPORT_ERRORS = [Net::OpenTimeout, Net::ReadTimeout, SocketError, SystemCallError, OpenSSL::SSL::SSLError].freeze

  def initialize(token: nil)
    @token = token
  end

  def repository(full_name) = JSON.parse(send_request(Net::HTTP::Get.new("/repos/#{full_name}")).body)

  def star(full_name)
    request = Net::HTTP::Put.new("/user/starred/#{full_name}")
    request.content_length = 0
    send_request(request)
  end

  private

  attr_reader :token

  def send_request(request)
    request["Accept"] = "application/vnd.github+json"
    request["X-GitHub-Api-Version"] = API_VERSION
    request["User-Agent"] = "sfruby"
    request["Authorization"] = "Bearer #{token}" if token
    response = Net::HTTP.start(API_HOST, use_ssl: true, open_timeout: TIMEOUT_SECONDS, read_timeout: TIMEOUT_SECONDS) { it.request(request) }
    raise Unauthorized, "GitHub refused the token" if response.is_a?(Net::HTTPUnauthorized)
    raise Error, "GitHub #{request.path} answered #{response.code}" unless response.is_a?(Net::HTTPSuccess)

    response
  rescue *TRANSPORT_ERRORS => error
    raise Error, "GitHub is unreachable: #{error.class}: #{error.message}"
  end
end
