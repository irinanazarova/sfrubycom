require "rails_helper"

describe "/job_alerts/:token/unsubscription" do
  let!(:alert) { create(:job_alert) }
  let(:path) { "/job_alerts/#{alert.generate_token_for(:unsubscribe)}/unsubscription" }

  describe "GET /" do
    let(:request) { get path }

    it "changes nothing, since mail scanners open links" do
      expect { request }.not_to change(JobAlert, :count)
      is_expected.to have_http_status(:ok)
    end
  end

  it "says that a damaged link did not turn the alert off" do
    get "/job_alerts/#{alert.generate_token_for(:unsubscribe).first(20)}/unsubscription"

    expect(response).to have_http_status(:not_found)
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
      expect { request }.to change(JobAlert, :count).by(-1)
      is_expected.to have_http_status(:ok)
    end

    it "works in an old browser" do
      safari_15 = "Mozilla/5.0 (iPhone; CPU iPhone OS 15_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/15.6 Mobile/15E148 Safari/604.1"

      expect { post path, headers: {"User-Agent" => safari_15} }.to change(JobAlert, :count).by(-1)
    end

    it "answers the same the second time" do
      post path
      post path

      expect(response).to have_http_status(:ok)
    end
  end
end
