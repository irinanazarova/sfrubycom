require "rails_helper"

describe "/my/profile" do
  describe "GET /" do
    let(:request) { get "/my/profile" }

    it { is_expected.to redirect_to("/auth/sign_in") }

    it "opens before the person has a profile", :signed_in do
      is_expected.to have_http_status(:ok)
    end
  end

  describe "PATCH /", :signed_in do
    let(:user) { create(:user, :with_profile) }
    let(:form_params) { {name: "Ada Lovelace", profile_attributes: {headline: "Rails engineer", published: "1"}} }
    let(:request) { patch "/my/profile", params: {user: form_params} }

    specify do
      is_expected.to redirect_to("/my/profile")
      expect(user.reload.name).to eq("Ada Lovelace")
      expect(user.profile).to have_attributes(headline: "Rails engineer", published: true)
    end

    it "does not take a handle" do
      form_params[:profile_attributes][:handle] = "matz"

      expect { request }.not_to change { user.profile.reload.handle }
    end

    it "shows an error" do
      form_params[:profile_attributes][:linkedin_url] = "https://example.com"

      is_expected.to have_http_status(:unprocessable_content)
    end
  end
end
