require "rails_helper"

describe User::Email do
  let_it_be(:user) { create(:user, email: "ada@example.com") }

  describe "#confirm" do
    it "refuses an address that another account confirmed first" do
      address = create(:user_email, :unconfirmed, user:, email: "shared@example.com")
      create(:user_email, email: "shared@example.com")

      expect(address.confirm).to be(false)
      expect(address.reload).not_to be_confirmed
    end

    it "ends the link that confirmed it" do
      address = create(:user_email, :unconfirmed, user:)
      token = address.generate_token_for(:confirmation)
      address.confirm

      expect(user.emails.find_by_token_for(:confirmation, token)).to be_nil
    end
  end

  it "is not confirmed while it is the main address of an account, and may wait, so that nobody learns whose it is" do
    [user, create(:user)].each do |person|
      address = create(:user_email, :unconfirmed, user: person, email: "ada@example.com")

      expect(address.confirm).to be(false)
      expect(address.reload).not_to be_confirmed
    end
  end
end
