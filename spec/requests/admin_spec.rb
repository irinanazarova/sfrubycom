require "rails_helper"

describe "/admin" do
  describe "GET /" do
    let(:request) { get "/admin" }

    it "is not found for regular users", :signed_in do
      is_expected.to have_http_status(:not_found)
    end

    context "when admin", :signed_in do
      let(:user) { create(:user, :admin) }

      it "is available" do
        is_expected.to have_http_status(:redirect)
        follow_redirect!
        expect(response).to have_http_status(:ok)
      end
    end

    it "asks guests to sign in" do
      is_expected.to redirect_to("/auth/sign_in")
    end
  end
end

describe "/dev/jobs" do
  describe "GET /" do
    let(:request) { get "/dev/jobs" }

    it "asks guests to sign in" do
      is_expected.to redirect_to("/auth/sign_in")
    end

    it "is not found for regular users", :signed_in do
      is_expected.to have_http_status(:not_found)
    end

    context "when admin", :signed_in do
      let(:user) { create(:user, :admin) }

      it "is available" do
        is_expected.to have_http_status(:ok).or have_http_status(:redirect)
      end
    end
  end
end
