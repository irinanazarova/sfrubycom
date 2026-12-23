require "rails_helper"

describe Auth::MagicLink do
  let(:user) { create(:user) }

  describe ".generate_for" do
    it "generates token for user" do
      token = described_class.generate_for(user)

      expect(token).not_to be_nil
      expect(described_class.authenticate(token)).to eq(user)
    end

    it "accepts a custom expiration" do
      token = described_class.generate_for(user, expires_in: 7.days)

      travel 6.days
      expect(described_class.authenticate(token)).to eq(user)

      travel 2.days
      expect(described_class.authenticate(token)).to be_nil
    end

    context "when user has no auth token" do
      before { user.update!(auth_token: nil) }

      it "creates a new auth token" do
        token = described_class.generate_for(user)

        expect(token).not_to be_nil
        expect(user.reload.auth_token).not_to be_nil
      end
    end
  end

  describe ".authenticate" do
    it "returns user for valid token" do
      token = described_class.generate_for(user)

      expect(described_class.authenticate(token)).to eq(user)
    end

    it "returns nil for token with invalid key" do
      encryptor = ActiveSupport::MessageEncryptor.new("invalid1" * 4)
      token = encryptor.encrypt_and_sign({token: user.auth_token}, purpose: :sign_in)

      expect(described_class.authenticate(token)).to be_nil
    end

    it "returns nil for token with no data" do
      token = described_class.encryptor.encrypt_and_sign({}, purpose: :sign_in)

      expect(described_class.authenticate(token)).to be_nil
    end

    it "returns nil for expired token" do
      token = described_class.encryptor.encrypt_and_sign({token: user.auth_token}, expires_in: -1, purpose: :sign_in)

      expect(described_class.authenticate(token)).to be_nil
    end

    it "returns nil for an invitation token" do
      token = Auth::RegistrationToken.generate(user.email, expires_in: 1.hour)

      expect(described_class.authenticate(token)).to be_nil
    end
  end
end
