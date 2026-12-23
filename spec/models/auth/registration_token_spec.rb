require "rails_helper"

describe Auth::RegistrationToken do
  describe ".generate" do
    it "generates token for email" do
      token = described_class.generate(" Alice@Example.com ")

      expect(described_class.lookup(token).email).to eq("alice@example.com")
    end

    it "expires after the invitation TTL" do
      token = described_class.generate("alice@example.com")

      travel (AppConfig.invitation_ttl_days - 1).days
      expect(described_class.lookup(token).email).to eq("alice@example.com")

      travel 2.days
      expect(described_class.lookup(token)).to be_nil
    end
  end

  describe ".lookup" do
    it "returns nil for an invalid token" do
      expect(described_class.lookup("invalid")).to be_nil
    end

    it "returns nil for a magic link token" do
      token = Auth::MagicLink.generate_for(create(:user))

      expect(described_class.lookup(token)).to be_nil
    end
  end
end
