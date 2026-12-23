require "rails_helper"

describe "/my/jobs/:job_slug/apply_clicks", :signed_in do
  describe "POST /" do
    let(:job) { create(:job) }
    let(:headers) { {"Sec-Fetch-Site" => "same-origin"} }
    let(:request) { post "/my/jobs/#{job.slug}/apply_clicks", headers: }

    around do |example|
      ActionController::Base.allow_forgery_protection = true
      example.run
    ensure
      ActionController::Base.allow_forgery_protection = false
    end

    it "takes the click that the browser reports" do
      expect { request }.to change(user.product_events.where(name: "apply_click", subject: job), :count).by(1)
      is_expected.to have_http_status(:no_content)
    end
  end
end
