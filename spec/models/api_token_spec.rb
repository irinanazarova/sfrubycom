require "rails_helper"

describe ApiToken do
  it "keeps only the digest of a new token, and shows the token once" do
    token = create(:api_token)

    expect(token.plain_token).to start_with("sfr_")
    expect(token.token_digest).to eq(described_class.digest(token.plain_token))
    expect(described_class.find(token.id).plain_token).to be_nil
  end

  describe ".authenticate" do
    it "finds an active token of an organizer" do
      token = create(:api_token)

      expect(described_class.authenticate(token.plain_token)).to eq(token)
    end

    it "refuses a revoked token, a token of a user who is no longer an organizer, and a wrong token" do
      revoked = create(:api_token).tap(&:revoke!)
      demoted = create(:api_token).tap { it.user.update!(admin: false) }

      expect(described_class.authenticate(revoked.plain_token)).to be_nil
      expect(described_class.authenticate(demoted.plain_token)).to be_nil
      expect(described_class.authenticate("sfr_wrong")).to be_nil
    end
  end

  describe "#record_use" do
    it "records the time of use at most once a minute" do
      token = create(:api_token)

      travel_to(Time.zone.local(2026, 12, 1, 10, 0)) { token.record_use }
      travel_to(Time.zone.local(2026, 12, 1, 10, 0, 30)) { token.record_use }

      expect(token.reload.last_used_at).to eq(Time.zone.local(2026, 12, 1, 10, 0))
    end
  end

  describe "#revoke!" do
    it "keeps the first revoke time when a token is revoked again" do
      token = create(:api_token)

      travel_to(Time.zone.local(2026, 12, 1)) { token.revoke! }
      travel_to(Time.zone.local(2026, 12, 2)) { token.revoke! }

      expect(token.reload.revoked_at).to eq(Time.zone.local(2026, 12, 1))
    end
  end
end
