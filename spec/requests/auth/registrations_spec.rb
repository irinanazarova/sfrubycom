require "rails_helper"

describe "/auth/registrations" do
  let(:email) { "invited@example.com" }
  let(:token) { Auth::RegistrationToken.generate(email, expires_in: 1.hour) }

  describe "GET /new" do
    let(:params) { {token:} }
    let(:request) { get new_auth_registration_path, params: }

    specify do
      is_expected.to have_http_status(:ok)
      expect(response.body).to include("invited@example.com")
    end

    context "when user exists" do
      before { create(:user, email:) }

      specify do
        is_expected.to redirect_to("/auth/sign_in")
        expect(flash[:alert]).to eq("An account with this email exists. Sign in to continue.")
      end
    end

    context "when the email is a confirmed address of a user" do
      before { create(:user_email, email:) }

      it { is_expected.to redirect_to("/auth/sign_in") }
    end

    specify "?token=invalid" do
      params[:token] = "invalid"

      is_expected.to redirect_to("/auth/sign_in")
      expect(flash[:alert]).to eq("This link is not valid or has expired. Enter your email to get a new one.")
    end
  end

  describe "POST /" do
    let(:form_params) { {token:, name: "Invited User"} }
    let(:params) { {auth_registration: form_params} }
    let(:request) { post auth_registrations_path, params: }

    specify do
      expect { request }.to change(User.where(email:, name: "Invited User"), :count).by(1)
      is_expected.to redirect_to("/")
    end

    specify "without name" do
      form_params[:name] = ""

      expect { request }.not_to change(User, :count)
      is_expected.to have_http_status(:unprocessable_content)
    end

    specify "with a name too long for an email" do
      form_params[:name] = "a" * (User::NAME_MAX_LENGTH + 1)

      expect { request }.not_to change(User, :count)
      is_expected.to have_http_status(:unprocessable_content)
    end

    it "does not mention an invitation that was revoked meanwhile" do
      invitation = create(:invitation)
      get "/join/#{invitation.code}"
      invitation.revoke
      request

      expect(flash[:notice]).to eq("Welcome!")
    end

    it "keeps an invitation that the person opened before" do
      get "/join/#{create(:invitation).code}"

      is_expected.to redirect_to("/my/profile")
      expect(flash[:notice]).to include("Connect GitHub")
      expect(session[:invitation_code]).to be_present
    end

    specify "with invalid token" do
      form_params[:token] = "invalid"

      expect { request }.not_to change(User, :count)
      is_expected.to redirect_to("/auth/sign_in")
    end

    context "when user exists" do
      before { create(:user, email:) }

      specify do
        expect { request }.not_to change(User, :count)
        is_expected.to redirect_to("/auth/sign_in")
      end
    end
  end
end
