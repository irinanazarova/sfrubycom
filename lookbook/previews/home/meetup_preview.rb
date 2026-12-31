module Home
  class MeetupPreview < ApplicationViewComponentPreview
    self.default_preview_template = "home/meetup_preview/default"

    # @!group States
    def next_meetup_and_recording = render_with

    def no_meetup_on_the_calendar = render_with(next_meetup: nil, more_upcoming: [])

    def no_recording = render_with(recording: nil)
    # @!endgroup

    private

    def render_with(**locals)
      super(
        next_meetup: build_event(name: "SF Ruby Meetup, January @ Datadog", registration_open: true, spots_remaining: 12),
        more_upcoming: [build_event(name: "SF Ruby Meetup, February @ GitHub", starts_at: Time.zone.parse("2027-02-24 01:00 UTC"))],
        recording: build_recording(talks: [["Autoloading in Rails", ["Ben Sheldon"], "GitHub", 275], ["Poetry: an AI-native UI framework for Rails", ["Matt Solt"], "Poetry", 5518]]),
        **locals
      )
    end
  end
end
