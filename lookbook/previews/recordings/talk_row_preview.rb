module Recordings
  class TalkRowPreview < ApplicationViewComponentPreview
    # @!group States
    def blank = render_with(row: RecordingForm::TalkRow.new)

    def filled = render_with(row: talk_row)

    def removed = render_with(row: talk_row(removed: true))

    def invalid = render_with(row: talk_row(title: "", start: "soon").tap(&:validate))
    # @!endgroup

    private

    def talk_row(**changes) = RecordingForm::TalkRow.new(start: "11:31", title: "Legacy Rails and the AI That Couldn't",
      speakers: "Madison Sites (Order.co)", summary: "Three rewrites, and what the agents missed.", **changes)
  end
end
