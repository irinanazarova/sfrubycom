module Pages
  class VoxelRacePreview < ApplicationViewComponentPreview
    self.default_preview_template = "pages/voxel_race_preview/default"

    def default = render_with
  end
end
