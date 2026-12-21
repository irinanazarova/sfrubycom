require "json"
require "net/http"
require "openssl"
require "uri"

module SFRuby
  class ApiClient
    Error = Class.new(StandardError)

    OPEN_TIMEOUT_SECONDS = 10
    READ_TIMEOUT_SECONDS = 30

    def initialize(url:, token:)
      @url = URI(url)
      @token = token
    end

    def get(path, query = {}) = request(Net::HTTP::Get, path, query:)

    def post(path, body) = request(Net::HTTP::Post, path, body:)

    def patch(path, body) = request(Net::HTTP::Patch, path, body:)

    private

    def request(verb, path, query: {}, body: nil)
      uri = @url.merge("/api/#{path}")
      uri.query = URI.encode_www_form(query) if query.any?

      http_request = verb.new(uri, "Authorization" => "Bearer #{@token}", "Accept" => "application/json", "Content-Type" => "application/json")
      http_request.body = JSON.generate(body) if body

      response = Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https", open_timeout: OPEN_TIMEOUT_SECONDS, read_timeout: READ_TIMEOUT_SECONDS) do
        it.request(http_request)
      end
      response_body = response.body.to_s
      parsed = response_body.empty? ? nil : JSON.parse(response_body)
      raise Error, "#{response.code} #{JSON.pretty_generate(parsed)}" unless response.is_a?(Net::HTTPSuccess)

      parsed
    rescue JSON::ParserError
      raise Error, "#{response.code} The server did not send JSON"
    rescue SystemCallError, SocketError, OpenSSL::SSL::SSLError, Net::OpenTimeout, Net::ReadTimeout => e
      raise Error, "Cannot connect to #{@url}: #{e.message}"
    end
  end
end
