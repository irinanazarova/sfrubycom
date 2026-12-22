require "rails_helper"

describe "/my/account", :signed_in do
  describe "GET /" do
    let(:request) { get "/my/account" }

    it { is_expected.to have_http_status(:ok) }
  end

  describe "DELETE /" do
    let(:request) { delete "/my/account" }

    specify do
      user
      expect { request }.to change(User, :count).by(-1)
      is_expected.to redirect_to("/")

      get "/my/account"
      expect(response).to redirect_to("/auth/sign_in")
    end
  end
end
