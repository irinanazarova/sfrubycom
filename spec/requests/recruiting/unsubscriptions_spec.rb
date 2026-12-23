require "rails_helper"

describe "/recruiting/recruiters/:token/unsubscription" do
  let(:recruiter) { create(:recruiter) }
  let(:path) { "/recruiting/recruiters/#{recruiter.generate_token_for(:unsubscribe)}/unsubscription" }

  describe "GET /" do
    let(:request) { get path }

    it "changes nothing" do
      is_expected.to have_http_status(:ok)
      expect(recruiter.reload).to be_summary_daily
    end
  end

  describe "POST /" do
    let(:request) { post path }

    specify do
      expect { request }.to change { recruiter.reload.summary_frequency }.to("off")
      is_expected.to have_http_status(:ok)
    end
  end

  it "says that a damaged link changed nothing" do
    get "/recruiting/recruiters/damaged/unsubscription"

    expect(response).to have_http_status(:not_found)
  end
end
