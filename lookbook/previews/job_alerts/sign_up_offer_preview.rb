module JobAlerts
  class SignUpOfferPreview < ApplicationViewComponentPreview
    def default = render_with(return_to: "/jobs?level=entry")
  end
end
