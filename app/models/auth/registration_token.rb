module Auth
  RegistrationToken = Data.define(:email, :return_path) do
    class << self
      def generate(email, expires_in:, return_path: nil)
        MagicLink.encryptor.encrypt_and_sign({email: User.normalize_value_for(:email, email), return_path:}.compact, expires_in:, purpose: :invitation)
      end

      def lookup(token)
        data = MagicLink.encryptor.decrypt_and_verify(token, purpose: :invitation)
        new(email: data["email"], return_path: data["return_path"]) if data&.dig("email").present?
      rescue ActiveSupport::MessageEncryptor::InvalidMessage
        nil
      end
    end
  end
end
