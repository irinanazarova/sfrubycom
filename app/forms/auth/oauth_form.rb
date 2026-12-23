module Auth
  class OAuthForm < ApplicationForm
    attribute :provider
    attribute :uid
    attribute :email
    attribute :name, default: proc { "" }
    attribute :github_login
    attribute :invitation_code

    normalizes :email, with: -> { User.normalize_value_for(:email, it) }

    validates :provider, :uid, presence: true
    validates :email, format: {with: URI::MailTo::EMAIL_REGEXP}
    validate :registration_allowed
    validate :no_other_account_of_provider

    private

    def submit!
      user = existing_user || create_user
      user.regenerate_auth_token if user.auth_token.blank?
      user.oauth_providers.find_or_create_by!(provider:, uid:)
      User::Profile.claim_handle!(user:, handle: github_login) if github_login
      accept_invitation(user) if invitation
      user
    end

    def create_user
      User.new(name:, email:).tap do |user|
        user.audience = invitation.audience if invitation
        user.save!
      end
    end

    def accept_invitation(user)
      return if invitation.accept(user:, github_login:)
      return refuse_login unless invitation.for_login?(github_login)
      return if existing_user || registration_open?

      errors.add(:base, :registration_closed)
      raise ActiveRecord::Rollback
    end

    def existing_user
      return @existing_user if defined?(@existing_user)

      @existing_user = User::OAuthProvider.find_by(provider:, uid:)&.user || User.with_confirmed_address(email)
    end

    def invitation = @invitation ||= invitation_code && Invitation.open.find_by(code: invitation_code)

    def registration_allowed
      return if existing_user || registration_open?
      return errors.add(:base, :registration_closed) unless invitation

      refuse_login unless invitation.for_login?(github_login)
    end

    def refuse_login = errors.add(:base, :invitation_for_another_login, login: invitation.github_login)

    def registration_open?
      case AppConfig.oauth_registration
      when "open" then true
      when "domains" then AppConfig.oauth_registration_domains.include?(email.to_s.split("@").last)
      end
    end

    def no_other_account_of_provider
      errors.add(:base, :another_account_connected) if existing_user && existing_user.oauth_providers.where(provider:).where.not(uid:).exists?
    end
  end
end
