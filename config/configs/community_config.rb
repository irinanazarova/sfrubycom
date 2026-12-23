class CommunityConfig < ApplicationConfig
  attr_config :slack_url, :luma_url, :substack_url, :talk_form_url, :cfp_url, :startup_demo_form_url, :startup_interview_url,
    :contact_email, :conference_email, :call_booking_url, :scholarship_application_url, :sponsorship_email, :sponsorship_contact_name, :slack_members_count, :x_url, :bluesky_url, :linkedin_url

  required :slack_url, :luma_url

  def x_handle = URI(x_url).path.delete_prefix("/")
end
