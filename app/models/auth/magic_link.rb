module Auth
  class MagicLink
    class << self
      def encryptor
        @encryptor ||= ActiveSupport::MessageEncryptor.new(
          Rails.application.key_generator.generate_key("auth/magic_link", 32)
        )
      end

      def generate_for(user, return_path: nil, expires_in: AppConfig.magic_link_ttl_minutes.minutes)
        user.regenerate_auth_token if user.auth_token.blank?
        encryptor.encrypt_and_sign({token: user.auth_token, return_path:}.compact, expires_in:, purpose: :sign_in)
      end

      def authenticate(token)
        auth_token = read(token)&.dig("token").presence
        auth_token && User.find_by(auth_token:)
      end

      def return_path(token) = read(token)&.dig("return_path")

      private

      def read(token)
        encryptor.decrypt_and_verify(token, purpose: :sign_in)
      rescue ActiveSupport::MessageEncryptor::InvalidMessage
        nil
      end
    end
  end
end
