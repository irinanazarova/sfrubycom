module Meetups
  class NextMeetupPreview < ApplicationViewComponentPreview
    self.default_preview_template = "meetups/next_meetup_preview/default"

    # @!group States
    def spots_left = render_with(event: build_event(cover_url: "https://images.lumacdn.com/event-covers/ij/f830047a-4a76-4b5e-9d13-5d59bdc86368.png",
      registration_open: true, spots_remaining: 12))

    def registration_open = render_with(event: build_event(registration_open: true))

    def no_cover_or_venue = render_with(event: build_event(venue: nil))
    # @!endgroup

    def more_upcoming = render_with(event: build_event(registration_open: true),
      more_upcoming: [build_event(name: "SF Ruby Meetup, January @ GitHub", starts_at: Time.zone.parse("2027-01-22 02:00 UTC")),
        build_event(name: "Rails Girls SF", kind: "workshop", starts_at: Time.zone.parse("2027-02-06 17:00 UTC"))],
      conference: Conference.new(name: "San Francisco Ruby Conference 2027", starts_on: Date.new(2027, 9, 9), ends_on: Date.new(2027, 9, 10)))
  end
end
