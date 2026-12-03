module Auth
  class MagicLink
    class << self
      def encryptor
        @encryptor ||= ActiveSupport::MessageEncryptor.new(
          Rails.application.key_generator.generate_key("auth/magic_link", 32)
        )
      end

      def generate_for(user, expires_in: AppConfig.magic_link_ttl_minutes.minutes)
        user.regenerate_auth_token if user.auth_token.blank?
        encryptor.encrypt_and_sign({token: user.auth_token}, expires_in:, purpose: :sign_in)
      end

      def authenticate(token)
        data = encryptor.decrypt_and_verify(token, purpose: :sign_in)
        return if data.blank? || data["token"].blank?

        User.find_by(auth_token: data["token"])
      rescue ActiveSupport::MessageEncryptor::InvalidMessage
        nil
      end
    end
  end
end
