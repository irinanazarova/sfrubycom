module SponsorPages
  class SoldOut2025Preview < ApplicationViewComponentPreview
    layout "lookbook/archive_preview"
    self.default_preview_template = "sponsor_pages/sold_out_2025_preview/default"

    # @!group States
    def with_sponsors = render_with(sponsors_count: 33)

    def without_sponsors = render_with(sponsors_count: 0)
    # @!endgroup
  end
end
