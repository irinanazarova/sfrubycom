module Meetups
  class UpcomingPreview < ApplicationViewComponentPreview
    self.default_preview_template = "meetups/upcoming_preview/default"

    # @!group States
    def next_meetup = render_with(next_meetup: build_event(registration_open: true),
      more_upcoming: [build_event(name: "SF Ruby Meetup, February @ GitHub", starts_at: Time.zone.parse("2027-02-24 01:00 UTC"))],
      conference: build_conference)

    def no_meetup = render_with(next_meetup: nil, more_upcoming: [], conference: nil)
    # @!endgroup
  end
end
