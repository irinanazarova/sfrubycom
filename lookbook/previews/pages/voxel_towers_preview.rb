module Pages
  class VoxelTowersPreview < ApplicationViewComponentPreview
    self.default_preview_template = "pages/voxel_towers_preview/default"

    # @!group Benchmarks

    def day = render_with(tone: "day", chart: :small_programs)

    def night = render_with(tone: "night", chart: :small_programs)

    # @!endgroup

    # @!group Frameworks

    def requests = render_with(tone: "day", chart: :requests)

    def memory = render_with(tone: "day", chart: :memory)

    # @!endgroup
  end
end
