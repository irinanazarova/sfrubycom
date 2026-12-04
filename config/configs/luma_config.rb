class LumaConfig < ApplicationConfig
  attr_config :api_key, :calendar_id, api_host: "public-api.luma.com"

  def configured? = api_key.present? && calendar_id.present?
end
