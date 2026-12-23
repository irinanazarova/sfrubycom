require "rails_helper"

describe "/join" do
  describe "GET /:code" do
    let(:invitation) { create(:invitation) }
    let(:request) { get "/join/#{invitation.code}" }

    it { is_expected.to have_http_status(:ok) }

    it "is gone when the invitation is revoked" do
      invitation.revoke

      is_expected.to have_http_status(:gone)
    end
  end
end
