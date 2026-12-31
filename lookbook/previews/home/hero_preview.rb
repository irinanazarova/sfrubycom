module Home
  class HeroPreview < ApplicationViewComponentPreview
    self.default_preview_template = "home/hero_preview/default"

    # @!group States
    def next_meetup_at_a_host = render_with(next_meetup: build_event(name: "SF Ruby Meetup, January @ Datadog", host_company: Company.new(name: "Datadog")))

    def next_meetup_at_a_venue = render_with(next_meetup: build_event(name: "SF Ruby Meetup", venue: "Datadog HQ"))

    def no_meetup_on_the_calendar = render_with(next_meetup: nil)
    # @!endgroup
  end
end
