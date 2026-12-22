module Posts
  class ClipPreview < ApplicationViewComponentPreview
    self.default_preview_template = "posts/clip_preview/default"

    # @!group States
    def with_cover = render_with(clip: build_clip)

    def later_clip_of_the_same_video = render_with(clip: build_clip, cover: false)
    # @!endgroup

    private

    def build_clip = Post::Block::Clip.from_url("https://youtu.be/8YZKBtf2a_w?t=3602", caption: "Jono shows the results")
  end
end
