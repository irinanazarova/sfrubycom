class GithubConfig < ApplicationConfig
  attr_config :client_id, :client_secret

  def oauth_configured? = client_id.present? && client_secret.present?
end
