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
      connect_account(user) unless invitation_for_another_login?
      accept_invitation(user) if invitation
      user
    end

    def create_user
      User.new(name: name.to_s.truncate(User::NAME_MAX_LENGTH), email:).tap do |user|
        user.audience = invitation.audience if invitation
        user.save!
      end
    end

    def connect_account(user)
      user.oauth_providers.find_or_create_by!(provider:, uid:)
      User::Profile.claim_handle!(user:, handle: github_login) if github_login
    end

    def accept_invitation(user)
      return if invitation.accept(user:, github_login:)
      return refuse_login if invitation_for_another_login?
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
      return if existing_user
      return refuse_login if invitation_for_another_login?

      errors.add(:base, :registration_closed) unless invitation || registration_open?
    end

    def invitation_for_another_login? = invitation && !invitation.for_login?(github_login)

    def refuse_login = errors.add(:base, :invitation_for_another_login, login: invitation.github_login)

    def registration_open? = AppConfig.registration_open_for?(email)

    def no_other_account_of_provider
      errors.add(:base, :another_account_connected) if existing_user && existing_user.oauth_providers.where(provider:).where.not(uid:).exists?
    end
  end
end
