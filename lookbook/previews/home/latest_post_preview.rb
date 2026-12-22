module Home
  class LatestPostPreview < ApplicationViewComponentPreview
    self.default_preview_template = "home/latest_post_preview/default"

    # @!group States
    def default = render_with(post: build_post)
    # @!endgroup
  end
end
