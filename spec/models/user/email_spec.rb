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

  it "is not the main address of any account" do
    expect(build(:user_email, :unconfirmed, user:, email: "ada@example.com")).to be_invalid
    expect(build(:user_email, :unconfirmed, email: "ada@example.com")).to be_invalid
  end
end
