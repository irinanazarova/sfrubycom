require "rails_helper"

describe "/join" do
  describe "GET /:code" do
    let(:invitation) { create(:invitation) }
    let(:request) { get "/join/#{invitation.code}" }

    it { is_expected.to have_http_status(:ok) }

    it "connects GitHub to the account of a signed-in member, so they do not get a second one", :signed_in do
      is_expected.to have_http_status(:ok)
      expect(response.body).to include("connect=true")
    end

    it "is gone when the invitation is revoked" do
      invitation.revoke

      is_expected.to have_http_status(:gone)
    end
  end
end
