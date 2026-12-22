module Videos
  class CategoryDotPreview < ApplicationViewComponentPreview
    self.default_preview_template = "videos/category_dot_preview/default"

    def every_category = render_with(categories: Video::Playlist::CATEGORIES)
  end
end
