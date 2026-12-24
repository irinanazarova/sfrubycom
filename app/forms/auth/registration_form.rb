module Auth
  class RegistrationForm < ApplicationForm
    self.model_name = "Auth::Registration"

    attribute :token
    attribute :email
    attribute :name

    validates :email, format: {with: URI::MailTo::EMAIL_REGEXP}
    validates :name, presence: true, length: {maximum: User::NAME_MAX_LENGTH}

    def submit!
      User.create!(email:, name:)
    end
  end
end
