require "rails_helper"

describe Auth::OAuthForm do
  let(:email) { "exAmplE@evilmartians.com " }
  let(:params) { {provider: "test-provider", uid: "test-uid", email:, name: "Alien"} }

  subject(:form) { described_class.new(params) }

  describe "#save" do
    context "when user doesn't exist" do
      around { |ex| AppConfig.with(registration: "open", &ex) }

      it "creates a new user, account and oauth credentials" do
        new_user_scope = User.where(email: "example@evilmartians.com", name: "Alien")

        expect { form.save }.to change(new_user_scope, :count).by(1)
          .and change(User::OAuthProvider.where(uid: "test-uid", provider: "test-provider").joins(:user).merge(new_user_scope), :count).by(1)
      end
    end

    context "with an invitation while registration is open" do
      around { |ex| AppConfig.with(registration: "open", &ex) }

      it "makes no account for another GitHub login, so the invited person does not end up with two" do
        invitation = create(:invitation, github_login: "ada")
        params.merge!(provider: "github", github_login: "mallory", invitation_code: invitation.code)

        expect { form.save }.not_to change(User, :count)
        expect(invitation.reload).to be_open
      end
    end

    it "signs in a member who opened the invitation of another login, and leaves GitHub for them to connect" do
      member = create(:user, email: params[:email])
      params.merge!(provider: "github", github_login: "mallory", invitation_code: create(:invitation, github_login: "ada").code)

      expect(form.save).to eq(member)
      expect(member.oauth_providers).to be_empty
      expect(form.errors).to be_added(:base, :invitation_for_another_login, login: "ada")
    end

    context "when user exists" do
      let_it_be(:user) { create(:user, email: "example@evilmartians.com", name: "Vasya") }

      it "doesn't create a new user" do
        expect { form.save }.not_to change(User, :count)

        expect(user.reload.name).to eq("Vasya")
      end
    end

    context "when registration is closed" do
      around { |ex| AppConfig.with(registration: "closed", &ex) }

      it "rejects authentication attempt" do
        is_expected.not_to be_valid

        expect(form.errors.full_messages).to include("Sign up with this account is not available. Ask an organizer for an invitation")
      end

      context "with an invitation" do
        let(:invitation) { create(:invitation, github_login: "ada") }

        before { params.merge!(provider: "github", github_login: "ada", invitation_code: invitation.code) }

        it "creates the account with its profile and accepts the invitation" do
          user = form.save

          expect(user.profile).to have_attributes(handle: "ada", published: false)
          expect(invitation.reload.user).to eq(user)
        end

        it "refuses another GitHub account and leaves the invitation open" do
          params[:github_login] = "mallory"

          expect { form.save }.not_to change(User, :count)
          expect(form.errors.full_messages.sole).to start_with("This invitation is for the GitHub account ada")
          expect(invitation.reload).to be_open
        end

        it "signs in a known person with another GitHub account and says why the invitation did not work" do
          user = create(:user, email: "example@evilmartians.com")
          params[:github_login] = "ada-work"

          expect(form.save).to eq(user)
          expect(form.errors.full_messages.sole).to start_with("This invitation is for the GitHub account ada")
          expect(invitation.reload).to be_open
        end

        it "creates no account when someone uses the invitation first" do
          rival = create(:user)
          allow(User).to receive(:new).and_wrap_original do |build, *args, **attributes|
            invitation.accept(user: rival, github_login: "ada")
            build.call(*args, **attributes)
          end

          expect { expect(form.save).to be_nil }.not_to change(User, :count)
          expect(form.errors).to be_added(:base, :registration_closed)
        end
      end

      context "when the email is a confirmed address of a user" do
        let(:user) { create(:user) }

        before { create(:user_email, user:, email: "example@evilmartians.com") }

        it "signs in the user" do
          expect(form.save).to eq(user)
        end

        it "refuses a second account of the same provider" do
          user.oauth_providers.create!(provider: "test-provider", uid: "first-uid")

          expect(form.save).to be(false)
        end
      end

      context "when user exists" do
        let_it_be(:user) { create(:user, email: "example@evilmartians.com") }

        it "signs in the user" do
          expect(form.save).to eq(user)
        end
      end

      context "when the account is connected" do
        let_it_be(:user) { create(:user, email: "other@example.com") }

        before { user.oauth_providers.create!(provider: "test-provider", uid: "test-uid") }

        it "signs in the user" do
          expect(form.save).to eq(user)
        end
      end
    end

    context "when registration is limited to domains" do
      around { |ex| AppConfig.with(registration: "domains", registration_domains: %w[evilmartians.com], &ex) }

      it "creates a user with an email from the domains" do
        expect { form.save }.to change(User, :count).by(1)
      end

      context "when not a martian" do
        let(:email) { "palkan@fromearth.com" }

        it "rejects authentication attempt" do
          is_expected.not_to be_valid

          expect(form.errors.full_messages).to include("Sign up with this account is not available. Ask an organizer for an invitation")
        end
      end
    end
  end
end
