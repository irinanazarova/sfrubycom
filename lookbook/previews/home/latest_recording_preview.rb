module Home
  class LatestRecordingPreview < ApplicationViewComponentPreview
    self.default_preview_template = "home/latest_recording_preview/default"

    # @!group States
    def default = render_with(video: build_recording(talks: [["Autoloading in Rails", ["Ben Sheldon"], "GitHub", 275]]))
    # @!endgroup
  end
end
