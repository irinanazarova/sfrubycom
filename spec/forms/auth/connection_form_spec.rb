require "rails_helper"

describe Auth::ConnectionForm do
  let_it_be(:user) { create(:user) }
  let(:params) { {user:, provider: "github", uid: "1", github_login: "ada"} }

  subject(:form) { described_class.new(params) }

  describe "#save" do
    it "gives the person the handle and the talks of their invitation" do
      person = create(:person)
      params[:invitation_code] = create(:invitation, person:, github_login: "ada").code

      expect(form.save).to eq(user)
      expect(user.reload.profile.handle).to eq("ada")
      expect(person.reload.user).to eq(user)
    end

    it "connects nothing when the invitation is for another GitHub account, since the person could not change it" do
      params[:invitation_code] = create(:invitation, github_login: "ada-dev").code

      expect { expect(form.save).to be(false) }.not_to change(User::OAuthProvider, :count)
      expect(form.errors.full_messages.sole).to include("ada-dev")
    end

    it "refuses a second GitHub account" do
      user.oauth_providers.create!(provider: "github", uid: "2")

      expect(form.save).to be(false)
      expect(form.errors).to be_added(:base, :another_account_connected)
    end
  end
end
