module Home
  class BandPreview < ApplicationViewComponentPreview
    self.default_preview_template = "home/band_preview/default"

    # @!group Tones
    def page = render_with(tone: "page")

    def paper = render_with(tone: "paper")

    def royal = render_with(tone: "royal")
    # @!endgroup
  end
end
