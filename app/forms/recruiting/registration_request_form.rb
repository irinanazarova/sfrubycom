module Recruiting
  class RegistrationRequestForm < ApplicationForm
    attribute :invitation
    attribute :email

    normalizes :email, with: -> { User.normalize_value_for(:email, it) }

    validates :email, format: {with: URI::MailTo::EMAIL_REGEXP}
    validate :email_on_company_domain, if: -> { errors.empty? }

    private

    def submit!
      RecruiterMailer.with(invitation:, email:).join.deliver_later
      true
    end

    def email_on_company_domain
      errors.add(:email, :of_another_company, company: invitation.company.name) unless invitation.company.owns_address?(email)
    end
  end
end
