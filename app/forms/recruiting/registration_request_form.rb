module Recruiting
  class RegistrationRequestForm < ApplicationForm
    attribute :invitation
    attribute :email

    normalizes :email, with: -> { User.normalize_value_for(:email, it) }

    validates :email, presence: true
    validate :address_of_company, if: -> { email.present? }

    private

    def submit!
      RecruiterMailer.with(invitation:, email:).join.deliver_later
      true
    end

    def address_of_company
      errors.add(:email, :of_another_company, company: invitation.company.name) unless invitation.company.owns_address?(email)
    end
  end
end
