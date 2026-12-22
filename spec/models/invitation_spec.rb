require "rails_helper"

describe Invitation do
  let(:user) { create(:user) }

  describe "#accept" do
    subject(:accept) { invitation.accept(user:, github_login: "Ada-Dev") }

    let(:person) { create(:person) }
    let(:invitation) { create(:invitation, person:, github_login: "https://github.com/ada-dev") }

    it "gives the account the talks of the invited speaker" do
      expect(accept).to be(true)
      expect(invitation).to have_attributes(user:, accepted_at: be_present)
      expect(user.people).to contain_exactly(person)
    end

    it "works once" do
      create(:invitation).accept(user:, github_login: "ada-dev")
      accept

      expect(invitation.accept(user: create(:user), github_login: "ada-dev")).to be(false)
      expect(person.reload.user).to eq(user)
    end

    it "refuses another GitHub account and stays open" do
      expect(invitation.accept(user:, github_login: "mallory")).to be(false)
      expect(invitation).to be_open
      expect(person.reload.user).to be_nil
    end

    it "refuses when revoked or expired" do
      invitation.revoke
      expect(accept).to be(false)

      expired = create(:invitation, expires_at: 1.minute.ago)
      expect(expired.accept(user:, github_login: nil)).to be(false)
    end
  end

  describe "#github_login" do
    it "is required for a speaker" do
      expect(build(:invitation, person: build(:person))).to be_invalid
    end

    it "is read from a link or a mention" do
      expect(["https://github.com/ada/", "@ada", "github.com/ada", "ada"].map { build(:invitation, github_login: it).github_login }).to all(eq("ada"))
    end
  end

  it "expires in 30 days by default" do
    freeze_time

    expect(create(:invitation).expires_at).to eq(30.days.from_now)
  end
end
