module Home
  class LatestPostPreview < ApplicationViewComponentPreview
    self.default_preview_template = "home/latest_post_preview/default"

    # @!group States
    def with_video_cover = render_with(post: build_post(body: "https://youtu.be/8YZKBtf2a_w"))

    def without_cover = render_with(post: build_post)
    # @!endgroup
  end
end
