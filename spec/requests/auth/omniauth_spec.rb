require "rails_helper"

describe "/auth/:provider/callback" do
  let(:auth_email) { "octocat@example.com" }
  let(:request) { post "/auth/developer/callback" }

  before do
    OmniAuth.config.mock_auth[:developer] = OmniAuth::AuthHash.new(
      provider: "developer", uid: "octocat", info: {email: auth_email, name: "Octocat"}
    )
    Rails.application.env_config["omniauth.auth"] = OmniAuth.config.mock_auth[:developer]
  end

  after { Rails.application.env_config.delete("omniauth.auth") }

  specify "an unknown account cannot sign up (registration is closed)" do
    expect { request }.not_to change(User, :count)
    is_expected.to redirect_to("/auth/sign_in")
  end

  context "when the organizer exists" do
    before { create(:user, email: auth_email) }

    specify "signs in and connects the account" do
      expect { request }.to change(User::OAuthProvider.where(provider: "developer", uid: "octocat"), :count).by(1)
        .and not_change(User, :count)
      is_expected.to redirect_to("/")
    end
  end

  describe "?connect" do
    let(:auth_email) { "elsewhere@example.com" }

    let(:request) do
      post "/auth/developer?connect=true"
      post "/auth/developer/callback"
    end

    context "with a signed-in person", :signed_in do
      it "connects the account to theirs, whatever its address" do
        expect { request }.to change(user.oauth_providers, :count).by(1).and not_change(User, :count)
        is_expected.to redirect_to("/my/profile")
      end

      it "drops an invitation for someone else, so the next try connects" do
        get "/join/#{create(:invitation, github_login: "someone-else").code}"

        expect { request }.not_to change(User::OAuthProvider, :count)
        expect(flash[:alert]).to include("someone-else")

        post "/auth/developer?connect=true"
        expect { post "/auth/developer/callback" }.to change(user.oauth_providers, :count).by(1)
      end

      it "changes nothing while an organizer looks at the site as someone else" do
        user.update!(admin: true)
        post "/admin/impersonation", params: {user_id: create(:user).id}

        expect { request }.not_to change(User::OAuthProvider, :count)
      end

      it "returns to the profile when the person cancels on GitHub" do
        get "/auth/failure", params: {message: "access_denied"}

        expect(response).to redirect_to("/my/profile")
      end

      it "leaves an account that another person uses" do
        create(:user).oauth_providers.create!(provider: "developer", uid: "octocat")

        expect { request }.not_to change(User::OAuthProvider, :count)
        expect(flash[:alert]).to include("belongs to another SF Ruby account")
      end
    end

    it "does not sign up a guest while registration is closed" do
      expect { request }.not_to change(User, :count)
    end
  end

  context "when registration is open" do
    around { |ex| AppConfig.with(registration: "open", &ex) }

    specify do
      expect { request }.to change(User.where(email: auth_email), :count).by(1)
      is_expected.to redirect_to("/")
    end
  end
end
