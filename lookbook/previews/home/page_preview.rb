module Home
  class PagePreview < ApplicationViewComponentPreview
    self.default_preview_template = "home/page_preview/default"

    layout "lookbook/page_preview"

    # @!group States
    def selling_the_next_conference = render_with

    def nothing_on_sale_and_no_meetup = render_with(ticket_tier: nil, next_meetup: nil, more_upcoming: [])
    # @!endgroup

    private

    def render_with(**locals)
      recap = build_conference(year: 2026, starts_on: Date.new(2026, 11, 10), ends_on: Date.new(2026, 11, 12))
      super(
        conference: build_conference, ticket_tier: TicketTier.new(name: "Early bird", price_usd: 199, ends_on: Date.new(2027, 4, 30)),
        sponsored_conference: recap, ticker_tiers: [
          build_sponsor_tier("Organizers", organizers: true, sponsors: [["Evil Martians", "tall"]]),
          build_sponsor_tier("Ruby Sponsors", sponsors: [["Buildkite"], ["Typesense"], ["WorkOS"]])
        ],
        skyline: build_skyline, crowd: [], lowest_sponsorship_usd: 4000,
        shortlist: build_shortlist, latest_post: build_post, latest_recording: build_recording(talks: [["Autoloading in Rails", ["Ben Sheldon"], "GitHub", 275]]),
        recap_conference: recap, recap_videos: [
          build_talk_video("Why start a new company on Rails (and AI) today", speaker: "Irina Nazarova", company: "Evil Martians", kind: "keynote"),
          build_talk_video("Ruby for AI and AI for Ruby", speaker: "Vladimir Dementyev", company: "Evil Martians", youtube_id: "vZxMkzulpXg", duration_seconds: 2369)
        ],
        next_meetup: build_event(name: "SF Ruby Meetup, January @ Datadog", registration_open: true),
        more_upcoming: [build_event(name: "SF Ruby Meetup, February @ GitHub", starts_at: Time.zone.parse("2027-02-24 01:00 UTC"))],
        soonest_conference: build_conference,
        **locals
      )
    end
  end
end
