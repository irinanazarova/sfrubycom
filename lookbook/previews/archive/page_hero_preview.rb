module Archive
  class PageHeroPreview < ApplicationViewComponentPreview
    layout "lookbook/archive_preview"
    self.default_preview_template = "archive/page_hero_preview/default"

    # @!group States
    def conference = render_with(title: "SF Ruby Conference 2026", label: "San Francisco",
      lede: "Thank you to every speaker, sponsor, volunteer and attendee. The talks are out. Photos are coming.", next_color: "surface-muted")

    def speakers = render_with(title: "Speakers 2025", label: "San Francisco",
      lede: "The 2025 lineup, kept as an archive. Open a talk for the abstract and the video.", next_color: "page")

    def without_crenel = render_with(title: "Sponsors 2025", next_color: nil)
    # @!endgroup
  end
end
