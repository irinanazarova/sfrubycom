class BlogSubscription
  module UnsubscriptionToken
    PURPOSE = :blog_unsubscription

    class << self
      def generate(email) = Auth::MagicLink.encryptor.encrypt_and_sign({email:}, purpose: PURPOSE)

      def email_from!(token)
        data = Auth::MagicLink.encryptor.decrypt_and_verify(token, purpose: PURPOSE)
        data ? data["email"] : raise(ActiveSupport::MessageEncryptor::InvalidMessage)
      end
    end
  end
end
