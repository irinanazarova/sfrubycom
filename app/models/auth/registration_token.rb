module Auth
  RegistrationToken = Data.define(:email) do
    class << self
      def generate(email, expires_in: AppConfig.invitation_ttl_days.days)
        MagicLink.encryptor.encrypt_and_sign({email: User.normalize_value_for(:email, email)}, expires_in:, purpose: :invitation)
      end

      def lookup(token)
        data = MagicLink.encryptor.decrypt_and_verify(token, purpose: :invitation)
        new(email: data["email"]) if data&.dig("email").present?
      rescue ActiveSupport::MessageEncryptor::InvalidMessage
        nil
      end
    end
  end
end
