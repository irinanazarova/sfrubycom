module Shared
  class SegmentsPreview < ApplicationViewComponentPreview
    self.default_preview_template = "shared/segments_preview/default"

    # @!group States
    def plain_text = render_with(segments: "Friday-night attendance for SF tech meetups reliably drops off.")

    def with_a_link = render_with(segments: ["Your Ruby roles are featured on ", {link: "sfruby.com/jobs", href: "/jobs"}, " for a year after your meetup."])

    def with_emphasis = render_with(segments: [{strong: "Hack Day"}, " is OSS contribution time, any weekday ", {em: "except Friday"}, ". Recording setup ", {aside: "(highly preferred)"}, "."])
    # @!endgroup
  end
end
