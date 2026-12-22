class GithubConfig < ApplicationConfig
  attr_config :client_id, :client_secret, :stars_client_id, :stars_client_secret

  def oauth_configured? = client_id.present? && client_secret.present?

  def stars_configured? = stars_client_id.present? && stars_client_secret.present?
end
