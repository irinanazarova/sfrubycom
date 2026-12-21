class CommunityConfig < ApplicationConfig
  attr_config :slack_url, :luma_url, :substack_url, :talk_form_url, :cfp_url, :startup_demo_form_url, :startup_interview_url,
    :contact_email, :sponsorship_email, :sponsorship_contact_name, :x_url, :bluesky_url, :linkedin_url

  required :slack_url, :luma_url
end
