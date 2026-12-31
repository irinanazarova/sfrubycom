module Pages
  class VoxelJitPreview < ApplicationViewComponentPreview
    self.default_preview_template = "pages/voxel_jit_preview/default"

    # @!group States

    def interpreted = render_with(state: "interpreted")

    def counted = render_with(state: "counted")

    def compiled = render_with(state: "compiled")

    def interactive = render_with(state: "interactive")

    # @!endgroup
  end
end
