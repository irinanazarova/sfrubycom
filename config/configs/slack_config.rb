class SlackConfig < ApplicationConfig
  attr_config :jobs_webhook_url

  def jobs_configured? = jobs_webhook_url.present?
end
