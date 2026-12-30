module ScheduleBlocks
  class TrackPreview < ApplicationViewComponentPreview
    self.default_preview_template = "schedule_blocks/track_preview/default"

    # @!group Tracks
    def main = render_with(track: "main")

    def blackbox = render_with(track: "blackbox")

    def workshop = render_with(track: "workshop")
    # @!endgroup
  end
end
