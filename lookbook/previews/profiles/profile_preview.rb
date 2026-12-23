module Profiles
  class ProfilePreview < ApplicationViewComponentPreview
    # @!group States
    def full
      profile = build_profile(bio: "I keep a large Rails monolith fast.\nCo-organizer of a study group.", linkedin_url: "https://linkedin.com/in/ada", website_url: "https://ada.example.com")
      render_with(profile:, talks: [build_conference_talk(speaker: "Ada Lovelace", title: "Fast Rails").tap { it.conference = build_conference_2026 }],
        gatherings: [build_event, build_conference_2026])
    end

    def new_member = render_with(profile: build_profile(headline: nil, location: nil), talks: [], gatherings: [])
    # @!endgroup
  end
end
