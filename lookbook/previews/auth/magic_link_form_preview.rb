module Auth
  class MagicLinkFormPreview < ApplicationViewComponentPreview
    self.default_preview_template = "auth/magic_link_form_preview/default"

    # @!group States
    def empty = render_with(form: RequestMagicLinkForm.new, sent: false)

    def sent = render_with(form: nil, sent: true)
    # @!endgroup
  end
end
