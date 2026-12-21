module SponsorTiers
  class WallPreview < ApplicationViewComponentPreview
    self.default_preview_template = "sponsor_tiers/wall_preview/default"

    # @!group States
    def tiers_of_each_size = render_with(tiers: [
      build_sponsor_tier("Organizers", logo_size: "xl", shares_row: true, organizers: true, sponsors: [["Evil Martians", "tall"]]),
      build_sponsor_tier("Pickaxe Sponsor", logo_size: "xl", shares_row: true, sponsors: [["Buildkite"]]),
      build_sponsor_tier("Ruby Sponsors", logo_size: "lg", sponsors: [["Typesense"], ["WorkOS"], ["Laravel Cloud", "wide"], ["Gusto"]]),
      build_sponsor_tier("Coffee Sponsor", logo_size: "md", shares_row: true, sponsors: [["AppSignal"]]),
      build_sponsor_tier("Community Sponsor", logo_size: "md", heading_tone: "community", shares_row: true, sponsors: [["Mux"]]),
      build_sponsor_tier("Emerald Sponsors", logo_size: "md", heading_tone: "emerald", sponsors: [["Chatwoot"], ["Chime"], ["Neon"]]),
      build_sponsor_tier("Travel Sponsors", logo_size: "sm", heading_tone: "muted", shares_row: true, sponsors: [["37signals"], ["Shopify"]]),
      build_sponsor_tier("Media Sponsors", logo_size: "xs", heading_tone: "muted", shares_row: true, sponsors: [["Speedshop"]])
    ])
    # @!endgroup
  end
end
