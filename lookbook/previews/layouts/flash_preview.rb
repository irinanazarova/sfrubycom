module Layouts
  class FlashPreview < ApplicationViewComponentPreview
    self.default_preview_template = "layouts/flash_preview/default"

    # @!group States
    def notice = render_with(notice: "Signed in successfully", alert: nil)

    def alert = render_with(notice: nil, alert: "The sign-in link is not valid or has expired")
    # @!endgroup
  end
end
