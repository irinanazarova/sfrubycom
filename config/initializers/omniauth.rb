OmniAuth.class_eval do
  class << self
    attr_accessor :providers
  end

  self.providers = []
end

OmniAuth::Builder.prepend(Module.new do
  def provider(name, ...)
    OmniAuth.providers << name.to_s
    super
  end
end)

OmniAuth.config.logger = Rails.logger

Rails.application.config.middleware.use OmniAuth::Builder do
  provider :developer unless Rails.env.production?

  if GithubConfig.oauth_configured?
    provider :github, GithubConfig.client_id, GithubConfig.client_secret, scope: "user:email", origin_param: false
  end
end
