class CommunityConfig < ApplicationConfig
  attr_config :slack_url, :luma_url, :substack_url, :talk_form_url,
    :x_url, :bluesky_url, :linkedin_url

  required :slack_url, :luma_url
end
