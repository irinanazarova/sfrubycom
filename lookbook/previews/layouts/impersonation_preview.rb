module Layouts
  class ImpersonationPreview < ApplicationViewComponentPreview
    self.default_preview_template = "layouts/impersonation_preview/default"

    def default = render_with(user: build_user(name: "Ada Lovelace", email: "ada@example.com"))
  end
end
