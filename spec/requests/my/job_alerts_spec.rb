require "rails_helper"

describe "/my/job_alerts", :signed_in do
  describe "POST /" do
    let(:params) { {level: "entry", q: "rails"} }
    let(:request) { post "/my/job_alerts", params: }

    specify do
      expect { request }.to change(user.job_alerts, :count).by(1)
      is_expected.to redirect_to("/jobs?level=entry&q=rails")
    end

    it "keeps the alert that the person has, and what it covered" do
      alert = create(:job_alert, user:, board_query: "level=entry&q=rails")

      expect { request }.not_to change { [JobAlert.count, alert.reload.covered_until] }
    end
  end

  describe "DELETE /:id" do
    it "removes only an alert of the person" do
      mine = create(:job_alert, user:)
      other = create(:job_alert)

      expect { delete "/my/job_alerts/#{mine.id}" }.to change(user.job_alerts, :count).by(-1)
      delete "/my/job_alerts/#{other.id}"

      expect(response).to have_http_status(:not_found)
    end
  end
end
