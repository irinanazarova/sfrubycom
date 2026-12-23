module Home
  class LatestRecordingPreview < ApplicationViewComponentPreview
    self.default_preview_template = "home/latest_recording_preview/default"

    # @!group States
    def with_talks = render_with(video: build_recording(talks: [
      ["Autoloading in Rails, GoodJob", ["Ben Sheldon"], "GitHub", 275],
      ["Community Announcements", ["Adarsh Pandit", "Marco Roth"], nil, 1606]
    ]))

    def without_talks = render_with(video: build_recording)
    # @!endgroup
  end
end
