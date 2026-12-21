module Videos
  class NowPlayingPreview < ApplicationViewComponentPreview
    self.default_preview_template = "videos/now_playing_preview/default"

    # @!group States
    def with_summary = render_with(row: Video::Playlist::Row.new(video: build_interview, chapter: nil, category: "studio"))

    def without_summary
      video = build_interview(description: nil)
      render_with(row: Video::Playlist::Row.new(video:, chapter: nil, category: "studio"))
    end
    # @!endgroup
  end
end
