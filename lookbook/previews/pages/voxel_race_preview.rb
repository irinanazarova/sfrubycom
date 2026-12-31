module Pages
  class VoxelRacePreview < ApplicationViewComponentPreview
    self.default_preview_template = "pages/voxel_race_preview/default"

    # @!group States

    def finished = render_with(animated: false)

    def animated = render_with(animated: true)

    # @!endgroup
  end
end
