module Shared
  class EmailSheetPreview < ApplicationViewComponentPreview
    self.default_preview_template = "shared/email_sheet_preview/default"

    # @!group States
    def with_subject = render_with(id: "post-job", title: "Post a Job", subject: "Post a Job on SF Ruby")

    def without_lede = render_with(id: "sponsor", title: "Email us about sponsoring", subject: nil, lede: nil)
    # @!endgroup
  end
end
