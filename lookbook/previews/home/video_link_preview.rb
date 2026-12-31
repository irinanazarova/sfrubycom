module Home
  class VideoLinkPreview < ApplicationViewComponentPreview
    self.default_preview_template = "home/video_link_preview/default"

    # @!group States
    def with_a_duration = render_with(video: build_opening_address, external: false, plays_in_place: false)

    def without_a_duration = render_with(video: build_recording, external: true, plays_in_place: false)

    def plays_in_place = render_with(video: build_opening_address, external: false, plays_in_place: true)
    # @!endgroup
  end
end
