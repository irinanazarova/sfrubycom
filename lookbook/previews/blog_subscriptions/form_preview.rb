module BlogSubscriptions
  class FormPreview < ApplicationViewComponentPreview
    # @!group States
    def empty = render_with(form: BlogSubscriptionRequestForm.new)

    def mistyped = render_with(form: BlogSubscriptionRequestForm.new(email: "ada@").tap(&:validate))
    # @!endgroup
  end
end
