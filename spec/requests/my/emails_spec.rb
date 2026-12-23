require "rails_helper"

describe "/my/emails", :signed_in do
  describe "POST /" do
    let(:form_params) { {email: "ada@work.example.com"} }
    let(:request) { post "/my/emails", params: {user_email: form_params} }

    specify do
      expect { request }.to change(user.emails.where(confirmed_at: nil), :count).by(1).and have_enqueued_mail(UserMailer, :email_confirmation)
      is_expected.to redirect_to("/my/profile")
    end

    it "refuses the address of another account, and does not tell that it has one" do
      post "/my/emails", params: {user_email: {email: "free@example.com"}}
      free_address_notice = flash[:notice]
      create(:user, email: "ada@work.example.com")

      expect { request }.not_to have_enqueued_mail
      expect(user.emails.pluck(:email)).to eq(["free@example.com"])
      expect(flash[:notice]).to eq(free_address_notice.sub("free@example.com", "ada@work.example.com"))
    end
  end

  describe "DELETE /:id" do
    it "removes only an address of the person" do
      mine = create(:user_email, user:)
      other = create(:user_email)

      expect { delete "/my/emails/#{mine.id}" }.to change(user.emails, :count).by(-1)
      delete "/my/emails/#{other.id}"

      expect(response).to have_http_status(:not_found)
    end
  end
end

describe "/my/email_confirmations", :signed_in do
  let(:address) { create(:user_email, :unconfirmed, user:) }
  let(:path) { "/my/email_confirmations/#{address.generate_token_for(:confirmation)}" }

  describe "GET /:token" do
    it "changes nothing, since mail scanners open links" do
      get path

      expect(response).to have_http_status(:ok)
      expect(address.reload).not_to be_confirmed
    end
  end

  describe "PATCH /:token" do
    it "confirms the address" do
      expect { patch path }.to change { address.reload.confirmed? }.to(true)
    end

    it "refuses the link in the session of another account" do
      confirmation_path = path
      sign_in(create(:user))

      expect { patch confirmation_path }.not_to change { address.reload.confirmed? }
      expect(response).to redirect_to("/my/profile")
    end
  end
end
