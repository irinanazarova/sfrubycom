require "rails_helper"

describe "/job_alerts/:token/unsubscription" do
  let(:alert) { create(:job_alert) }
  let(:path) { "/job_alerts/#{alert.generate_token_for(:unsubscribe)}/unsubscription" }

  describe "GET /" do
    let(:request) { get path }

    it "changes nothing, since mail scanners open links" do
      path
      expect { request }.not_to change(JobAlert, :count)
      is_expected.to have_http_status(:ok)
    end
  end

  describe "POST /" do
    let(:request) { post path, params: {"List-Unsubscribe" => "One-Click"}, headers: {"Sec-Fetch-Site" => "cross-site"} }

    around do |example|
      ActionController::Base.allow_forgery_protection = true
      example.run
    ensure
      ActionController::Base.allow_forgery_protection = false
    end

    it "turns the alert off without a session or a CSRF token" do
      path
      expect { request }.to change(JobAlert, :count).by(-1)
      is_expected.to have_http_status(:ok)
    end

    it "answers the same the second time" do
      post path
      post path

      expect(response).to have_http_status(:ok)
    end
  end
end
