module Auth
  class OAuthForm < ApplicationForm
    attribute :provider
    attribute :uid
    attribute :email
    attribute :name, default: proc { "" }

    before_validation do
      self.email = User.normalize_value_for(:email, email)
    end

    validates :provider, :uid, :email, presence: true
    validate :registration_allowed

    def submit!
      creds = User::OAuthProvider.find_by(provider:, uid:)
      return creds.user if creds

      user = User.create_with(name:).find_or_create_by!(email:)
      user.regenerate_auth_token if user.auth_token.blank?
      user.oauth_providers.create_or_find_by!(provider:, uid:)
      user
    end

    private

    def registration_allowed
      return if User::OAuthProvider.exists?(provider:, uid:) || User.exists?(email:)

      case AppConfig.oauth_registration
      when "open" then return
      when "domains" then return if AppConfig.oauth_registration_domains.include?(email.to_s.split("@").last)
      end

      errors.add(:base, :registration_closed)
    end
  end
end
