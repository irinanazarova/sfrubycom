require "rails_helper"

describe "/auth" do
  describe "DELETE /sign_out" do
    let(:request) { delete auth_sign_out_path }

    specify do
      is_expected.to redirect_to(auth_sign_in_path)
      expect(response).to have_http_status(:see_other)
      expect(cookies[:session_token]).to be_blank
    end
  end

  describe "GET /sign_in from a Turbo frame" do
    it "asks Turbo for a full page, since the frame of an expired session is not on it" do
      get "/auth/sign_in", headers: {"Turbo-Frame" => "marks"}
      expect(response.body).to include("turbo-visit-control")

      get "/auth/sign_in"
      expect(response.body).not_to include("turbo-visit-control")
    end
  end
end
