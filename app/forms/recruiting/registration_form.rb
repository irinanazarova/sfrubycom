module Recruiting
  class RegistrationForm < ApplicationForm
    attribute :invitation
    attribute :email
    attribute :name

    validates :email, format: {with: URI::MailTo::EMAIL_REGEXP}
    validates :name, presence: true, length: {maximum: User::NAME_MAX_LENGTH}, unless: :existing_user

    def existing_user = @existing_user ||= User.with_confirmed_address(email)

    private

    def submit!
      user = existing_user || User.create!(email:, name:, audience: "recruiter")
      user.regenerate_auth_token if user.auth_token.blank?
      return user if invitation.accept(user:, github_login: nil)

      errors.add(:base, :invitation_closed)
      raise ActiveRecord::Rollback
    end
  end
end
