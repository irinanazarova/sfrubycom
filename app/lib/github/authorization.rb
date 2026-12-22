require "net/http"

class Github::Authorization
  Error = Class.new(StandardError)

  AUTHORIZE_URL = "https://github.com/login/oauth/authorize"
  TOKEN_URI = URI("https://github.com/login/oauth/access_token")

  def initialize(client_id:, client_secret:)
    @client_id = client_id
    @client_secret = client_secret
  end

  def url(state:, redirect_uri:) = "#{AUTHORIZE_URL}?#{{client_id:, state:, redirect_uri:}.to_query}"

  def token_for(code:, redirect_uri:)
    response = Net::HTTP.post(TOKEN_URI, {client_id:, client_secret:, code:, redirect_uri:}.to_query, {"Accept" => "application/json"})
    raise Error, "GitHub answered #{response.code}" unless response.is_a?(Net::HTTPSuccess)

    answer = JSON.parse(response.body)
    answer["access_token"] || raise(Error, "GitHub gave no token: #{answer["error"]}")
  rescue *Github::Client::TRANSPORT_ERRORS => error
    raise Error, "GitHub is unreachable: #{error.class}: #{error.message}"
  end

  private

  attr_reader :client_id, :client_secret
end
