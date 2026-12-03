require "rails_helper"

describe User do
  describe "#email" do
    it "normalizes email" do
      user = create(:user, email: " Alice@Example.COM ")

      expect(user.email).to eq("alice@example.com")
    end
  end
end
