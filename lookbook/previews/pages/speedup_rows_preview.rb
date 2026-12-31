module Pages
  class SpeedupRowsPreview < ApplicationViewComponentPreview
    self.default_preview_template = "pages/speedup_rows_preview/default"

    # @!group Benchmarks

    def day = render_with(chart: "small_programs", tone: "day")

    def night = render_with(chart: "small_programs", tone: "night")

    # @!endgroup

    # @!group Frameworks

    def requests = render_with(chart: "requests", tone: "surface")

    def memory = render_with(chart: "memory", tone: "surface")

    def duel = render_with(chart: "duel", tone: "day")

    # @!endgroup
  end
end
