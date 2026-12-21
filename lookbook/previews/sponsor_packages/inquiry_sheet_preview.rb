module SponsorPackages
  class InquirySheetPreview < ApplicationViewComponentPreview
    self.default_preview_template = "sponsor_packages/inquiry_sheet_preview/default"

    # @!group States
    def general = render_with(inquiry: "2027 sponsorship", title: "Email us about sponsoring 2027", lede: nil)

    def package = render_with(inquiry: "Pickaxe tier ($20,000)", title: "Ask about Pickaxe",
      lede: "Pickaxe tier: $20,000 USD. Email Vica to discuss availability and terms.")
    # @!endgroup
  end
end
