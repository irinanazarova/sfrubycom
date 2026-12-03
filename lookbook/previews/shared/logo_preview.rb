module Shared
  class LogoPreview < ApplicationViewComponentPreview
    self.default_preview_template = "shared/logo_preview/default"

    def default = render_with
  end
end
