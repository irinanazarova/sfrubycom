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

  describe "GET /sign_in?return_to=" do
    let(:sign_in_by_link) { get auth_magic_link_path(Auth::MagicLink.generate_for(user)) }

    it "returns to the page of the site after sign-in" do
      get auth_sign_in_path(return_to: "/jobs?level=entry")
      sign_in_by_link

      expect(response).to redirect_to("/jobs?level=entry")
    end

    it "ignores a path too long for the session cookie" do
      get auth_sign_in_path(return_to: "/jobs?q=#{"a" * 4_000}")
      expect(response).to have_http_status(:ok)

      sign_in_by_link
      expect(response).to redirect_to("/")
    end

    %w[https://evil.example.com //evil.example.com].each do |return_to|
      it "ignores #{return_to}, a page of another site" do
        get auth_sign_in_path(return_to:)
        sign_in_by_link

        expect(response).to redirect_to("/")
      end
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
