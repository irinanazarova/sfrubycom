module Shared
  class HeroStatsPreview < ApplicationViewComponentPreview
    self.default_preview_template = "shared/hero_stats_preview/default"

    # @!group States
    def four_tones = render_with(aria_label: "SF Ruby in numbers", stats: [
      {value: 36, label: "Ruby Startups"},
      {value: 80, label: "Conference Videos", tone: "ruby"},
      {value: 130, label: "Open Jobs", tone: "coin"},
      {value: CommunityConfig.slack_members_count, label: "Slack Members", tone: "sky"}
    ])

    def two_stats = render_with(aria_label: "The photo gallery", stats: [{value: 4, label: "Albums"}, {value: 88, label: "Photos", tone: "coin"}])
    # @!endgroup
  end
end
