module Home
  class RowPreview < ApplicationViewComponentPreview
    self.default_preview_template = "home/row_preview/default"

    # @!group States
    def job = render_with(title: "Senior Rails Engineer", meta: "Gusto, San Francisco (hybrid)")

    def entry_level_job = render_with(title: "Software Engineer, New Grad", meta: "Chime, San Francisco", badge: "Entry level")

    def talk_with_a_start_time = render_with(title: "Autoloading in Rails", meta: "Ben Sheldon, GitHub", timecode: "4:35", external: true)

    def without_meta = render_with(title: "Autoloading in Rails", meta: nil)
    # @!endgroup

    private

    def render_with(**locals) = super(href: "#", **locals)
  end
end
