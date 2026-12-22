require "net/http"

class Github::Client
  Error = Class.new(StandardError)
  Unauthorized = Class.new(Error)
  NotFound = Class.new(Error)
  RateLimited = Class.new(Error)

  API_HOST = "api.github.com"
  API_VERSION = "2022-11-28"
  TIMEOUT_SECONDS = 5
  TRANSPORT_ERRORS = [Net::OpenTimeout, Net::ReadTimeout, SocketError, SystemCallError, EOFError, OpenSSL::SSL::SSLError].freeze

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

  def send_request(request, follow_move: true)
    request["Accept"] = "application/vnd.github+json"
    request["X-GitHub-Api-Version"] = API_VERSION
    request["User-Agent"] = "sfruby"
    request["Authorization"] = "Bearer #{token}" if token
    response = Net::HTTP.start(API_HOST, use_ssl: true, open_timeout: TIMEOUT_SECONDS, read_timeout: TIMEOUT_SECONDS) { it.request(request) }
    return response if response.is_a?(Net::HTTPSuccess)
    return send_request(moved_request(request, response), follow_move: false) if follow_move && response.is_a?(Net::HTTPRedirection)

    raise error_class(response), "GitHub #{request.path} answered #{response.code}"
  rescue *TRANSPORT_ERRORS => error
    raise Error, "GitHub is unreachable: #{error.class}: #{error.message}"
  end

  def moved_request(request, response)
    location = URI(response["Location"].to_s)
    raise Error, "GitHub moved #{request.path} to another host" unless location.host == API_HOST

    request.class.new(location.request_uri).tap { it.content_length = 0 if request.request_body_permitted? }
  end

  def error_class(response)
    case response
    when Net::HTTPUnauthorized then Unauthorized
    when Net::HTTPNotFound then NotFound
    when Net::HTTPForbidden, Net::HTTPTooManyRequests then (response["x-ratelimit-remaining"] == "0") ? RateLimited : Error
    else Error
    end
  end
end
