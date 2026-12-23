module Home
  class HeroPreview < ApplicationViewComponentPreview
    self.default_preview_template = "home/hero_preview/default"

    # @!group States
    def early_bird = render_with(ticket_tier: TicketTier.new(name: "Early bird", price_usd: 199, ends_on: Date.new(2027, 4, 30)))

    def tier_without_a_deadline = render_with(ticket_tier: TicketTier.new(name: "Company-sponsored", price_usd: 650))

    def nothing_on_sale = render_with(ticket_tier: nil)

    def no_open_roles = render_with(ticket_tier: nil, skyline: Job::Skyline.new([]))
    # @!endgroup

    private

    def render_with(**locals)
      super(conference: build_conference, sponsored_conference: build_conference(year: 2026), ticker_tiers: [
        build_sponsor_tier("Organizers", organizers: true, sponsors: [["Evil Martians", "tall"]]),
        build_sponsor_tier("Ruby Sponsors", sponsors: [["Buildkite"], ["Typesense"], ["WorkOS"]])
      ], skyline: build_skyline, crowd: [], **locals)
    end
  end
end
