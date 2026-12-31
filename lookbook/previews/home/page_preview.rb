module Home
  class PagePreview < ApplicationViewComponentPreview
    self.default_preview_template = "home/page_preview/default"

    layout "lookbook/page_preview"

    # @!group States
    def everything_on_the_calendar = render_with

    def nothing_on_sale_and_no_meetup = render_with(ticket_tier: nil, opening_address: nil, next_meetup: nil, more_upcoming: [])
    # @!endgroup

    private

    def render_with(**locals)
      super(
        conference: build_conference, ticket_tier: TicketTier.new(name: "Early bird", price_usd: 199, ends_on: Date.new(2027, 4, 30)),
        sponsored_conference: build_conference(year: 2026), ticker_tiers: [
          build_sponsor_tier("Organizers", organizers: true, sponsors: [["Evil Martians", "tall"]]),
          build_sponsor_tier("Ruby Sponsors", sponsors: [["Buildkite"], ["Typesense"], ["WorkOS"]])
        ],
        opening_address: build_opening_address, report: BenchmarkReport.ruby_vs_python,
        shortlist: build_shortlist, latest_post: build_post, latest_recording: build_recording(talks: [["Autoloading in Rails", ["Ben Sheldon"], "GitHub", 275]]),
        next_meetup: build_event(name: "SF Ruby Meetup, January @ Datadog", host_company: Company.new(name: "Datadog"), registration_open: true),
        more_upcoming: [build_event(name: "SF Ruby Meetup, February @ GitHub", starts_at: Time.zone.parse("2027-02-24 01:00 UTC"))],
        **locals
      )
    end
  end
end
