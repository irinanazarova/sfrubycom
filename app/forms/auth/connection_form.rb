module Auth
  class ConnectionForm < ApplicationForm
    attribute :user
    attribute :provider
    attribute :uid
    attribute :github_login
    attribute :invitation_code

    validates :user, :provider, :uid, presence: true
    validate :account_of_nobody_else, :no_other_account_of_provider, :invitation_for_this_login

    private

    def submit!
      user.oauth_providers.find_or_create_by!(provider:, uid:)
      User::Profile.claim_handle!(user:, handle: github_login) if github_login
      invitation&.accept(user:, github_login:)
      user
    end

    def invitation = @invitation ||= invitation_code && Invitation.open.find_by(code: invitation_code)

    def account_of_nobody_else
      errors.add(:base, :account_of_another_user) if User::OAuthProvider.where(provider:, uid:).where.not(user:).exists?
    end

    def no_other_account_of_provider
      errors.add(:base, :another_account_connected) if user && user.oauth_providers.where(provider:).where.not(uid:).exists?
    end

    def invitation_for_this_login
      errors.add(:base, :invitation_for_another_login, login: invitation.github_login) if invitation && !invitation.for_login?(github_login)
    end
  end
end
