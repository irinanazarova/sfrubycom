module Auth
  WorkAddressToken = Data.define(:invitation_code, :email) do
    class << self
      def generate(invitation:, email:)
        MagicLink.encryptor.encrypt_and_sign({invitation_code: invitation.code, email: User.normalize_value_for(:email, email)}, expires_at: invitation.expires_at, purpose: :work_address)
      end

      def lookup(token)
        data = MagicLink.encryptor.decrypt_and_verify(token, purpose: :work_address)
        new(invitation_code: data["invitation_code"], email: data["email"]) if data
      rescue ActiveSupport::MessageEncryptor::InvalidMessage
        nil
      end
    end
  end
end
