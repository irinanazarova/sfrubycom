module SponsorTiers
  class TickerPreview < ApplicationViewComponentPreview
    self.default_preview_template = "sponsor_tiers/ticker_preview/default"

    # @!group States
    def organizers_and_sponsors = render_with(year: 2026, tiers: [
      build_sponsor_tier("Organizers", organizers: true, sponsors: [["Evil Martians", "tall"]]),
      build_sponsor_tier("Pickaxe Sponsor", sponsors: [["Buildkite"]]),
      build_sponsor_tier("Ruby Sponsors", sponsors: [["Typesense"], ["WorkOS"], ["Laravel Cloud", "wide"]])
    ])

    def sponsors_only = render_with(year: 2027, tiers: [build_sponsor_tier("Ruby tier", sponsors: [["Gusto"], ["Figma"]])])
    # @!endgroup
  end
end
