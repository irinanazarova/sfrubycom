class BlogSubscription
  ConfirmationToken = Data.define(:email) do
    class << self
      def generate(email)
        Auth::MagicLink.encryptor.encrypt_and_sign({email: BlogSubscription.normalize_value_for(:email, email)}, expires_in: CONFIRMATION_TTL, purpose: :blog_subscription)
      end

      def lookup(token)
        data = Auth::MagicLink.encryptor.decrypt_and_verify(token, purpose: :blog_subscription)
        new(email: data["email"]) if data
      rescue ActiveSupport::MessageEncryptor::InvalidMessage
        nil
      end
    end
  end
end
