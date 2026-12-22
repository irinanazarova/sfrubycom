require "net/http"

class Github::Authorization
  Error = Class.new(StandardError)

  TIMEOUT_SECONDS = Github::Client::TIMEOUT_SECONDS
  AUTHORIZE_URL = "https://github.com/login/oauth/authorize"
  TOKEN_URI = URI("https://github.com/login/oauth/access_token")

  def initialize(client_id:, client_secret:)
    @client_id = client_id
    @client_secret = client_secret
  end

  def url(state:, redirect_uri:) = "#{AUTHORIZE_URL}?#{{client_id:, state:, redirect_uri:}.to_query}"

  def token_for(code:, redirect_uri:)
    request = Net::HTTP::Post.new(TOKEN_URI, "Accept" => "application/json")
    request.form_data = {client_id:, client_secret:, code:, redirect_uri:}
    response = Net::HTTP.start(TOKEN_URI.host, use_ssl: true, open_timeout: TIMEOUT_SECONDS, read_timeout: TIMEOUT_SECONDS) { it.request(request) }
    raise Error, "GitHub answered #{response.code}" unless response.is_a?(Net::HTTPSuccess)

    answer = JSON.parse(response.body)
    answer["access_token"] || raise(Error, "GitHub gave no token: #{answer["error"]}")
  rescue JSON::ParserError
    raise Error, "GitHub gave an answer that is not JSON"
  rescue *Github::Client::TRANSPORT_ERRORS => error
    raise Error, "GitHub is unreachable: #{error.class}: #{error.message}"
  end

  private

  attr_reader :client_id, :client_secret
end
