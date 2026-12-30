require "rails_helper"

describe "/my/account", :signed_in do
  describe "GET /" do
    let(:request) { get "/my/account" }

    it { is_expected.to have_http_status(:ok) }
  end

  describe "DELETE /" do
    let(:params) { {user_id: user.id} }
    let(:request) { delete "/my/account", params: }

    specify do
      user
      expect { request }.to change(User, :count).by(-1)
      is_expected.to redirect_to("/")

      get "/my/account"
      expect(response).to redirect_to("/auth/sign_in")
    end

    it "ends the blog emails to every address of the person" do
      address = create(:user_email, user:)
      [user.email, address.email].each { create(:blog_subscription, email: it) }
      create(:blog_subscription)

      expect { request }.to change(BlogSubscription, :count).from(3).to(1)
    end

    it "keeps the account when the page was open for another one" do
      params[:user_id] = create(:user).id

      expect { request }.not_to change(User, :count)
      expect(flash[:alert]).to be_present
    end
  end
end
