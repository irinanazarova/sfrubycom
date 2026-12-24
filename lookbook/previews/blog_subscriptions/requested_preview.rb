module BlogSubscriptions
  class RequestedPreview < ApplicationViewComponentPreview
    # @!group States
    def waiting_for_confirmation = render_with(subscribed: false)

    def subscribed = render_with(subscribed: true)
    # @!endgroup
  end
end
