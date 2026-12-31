module Pages
  class VoxelJitPreview < ApplicationViewComponentPreview
    self.default_preview_template = "pages/voxel_jit_preview/default"

    # @!group States

    def interpreted = render_with(compiled: false)

    def compiled = render_with(compiled: true)

    # @!endgroup
  end
end
