module Auth
  class RequestMagicLinkForm < ApplicationForm
    self.model_name = "Auth::MagicLink"

    attribute :email
    attribute :return_path

    normalizes :email, with: -> { User.normalize_value_for(:email, it) }

    validates :email, format: {with: URI::MailTo::EMAIL_REGEXP}

    def submit!
      if (user = User.with_confirmed_address(email))
        UserMailer.with(user:, email:).magic_link(MagicLink.generate_for(user, return_path:)).deliver_later
      elsif AppConfig.registration_open_for?(email)
        UserMailer.with(email:).registration(registration_token).deliver_later
      end
      true
    end

    private

    def registration_token = RegistrationToken.generate(email, return_path:, expires_in: AppConfig.magic_link_ttl_minutes.minutes)
  end
end
