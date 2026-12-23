require "rails_helper"

describe "/recruiting/settings", :signed_in do
  let(:recruiter) { create(:recruiter) }
  let(:user) { recruiter.user }

  describe "GET /" do
    let(:request) { get "/recruiting/settings" }

    it { is_expected.to have_http_status(:ok) }

    it "is closed for a removed recruiter" do
      recruiter.remove

      is_expected.to have_http_status(:forbidden)
    end

    context "as an engineer" do
      let(:user) { create(:user) }

      it { is_expected.to have_http_status(:not_found) }
    end
  end

  describe "PATCH /" do
    let(:form_params) { {summary_frequency: "weekly"} }
    let(:request) { patch "/recruiting/settings", params: {recruiter: form_params} }

    specify do
      expect { request }.to change { recruiter.reload.summary_frequency }.to("weekly")
      is_expected.to redirect_to("/recruiting/settings")
    end

    it "refuses a frequency that does not exist" do
      form_params[:summary_frequency] = "hourly"

      is_expected.to have_http_status(:unprocessable_content)
    end
  end
end
