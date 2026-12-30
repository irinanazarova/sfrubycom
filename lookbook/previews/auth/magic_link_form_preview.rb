module Auth
  class MagicLinkFormPreview < ApplicationViewComponentPreview
    self.default_preview_template = "auth/magic_link_form_preview/default"

    # @!group States
    def empty = render_with(form: RequestMagicLinkForm.new, sent: false)

    def too_many_links = render_with(form: RequestMagicLinkForm.new(email: "ada@example.com").tap { it.errors.add(:base, I18n.t("auth.magic_links.create.too_many")) }, sent: false)

    def sent = render_with(form: nil, sent: true)
    # @!endgroup
  end
end
