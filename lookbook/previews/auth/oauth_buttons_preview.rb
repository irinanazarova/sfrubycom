module Auth
  class OAuthButtonsPreview < ApplicationViewComponentPreview
    self.default_preview_template = "auth/oauth_buttons_preview/default"

    # @!group Providers
    def all = render_with(providers: %w[github google_oauth2 developer])

    def configured = render_with(providers: OmniAuth.providers)
    # @!endgroup
  end
end
