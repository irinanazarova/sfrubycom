module Home
  class SectionPreview < ApplicationViewComponentPreview
    self.default_preview_template = "home/section_preview/default"

    # @!group States
    def stacked_on_paper = render_with(tone: "paper", layout: "stack")

    def split_on_surface = render_with(tone: "surface", layout: "split")
    # @!endgroup

    private

    def render_with(**locals) = super(id: "example", **locals)
  end
end
