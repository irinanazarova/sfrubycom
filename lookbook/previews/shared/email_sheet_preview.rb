module Shared
  class EmailSheetPreview < ApplicationViewComponentPreview
    self.default_preview_template = "shared/email_sheet_preview/default"

    # @!group States
    def with_subject = render_with(id: "post-job", title: "Post a Job", subject: "Post a Job on SF Ruby")

    def without_lede = render_with(id: "sponsor", title: "Email us about sponsoring", subject: nil, lede: nil)

    def other_address_with_hidden_subject = render_with(id: "sponsor-contact", title: "Email us about sponsoring", lede: nil,
      email: "sponsors@example.com", subject: "SF Ruby 2026 Sponsorship", shows_subject: false)

    def with_body = render_with(id: "sponsor-inquiry", title: "Ask about Pickaxe", lede: nil,
      subject: "SF Ruby 2027: Pickaxe tier ($20,000)", body: "Hi,\n\nWe're interested in Pickaxe tier.", shows_subject: false)
    # @!endgroup
  end
end
