module Pages
  class SpeedupRowsPreview < ApplicationViewComponentPreview
    self.default_preview_template = "pages/speedup_rows_preview/default"

    # @!group Tones

    def day = render_with(tone: "day")

    def night = render_with(tone: "night")

    # @!endgroup
  end
end
