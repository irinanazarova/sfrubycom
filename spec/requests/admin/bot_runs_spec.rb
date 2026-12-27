require "rails_helper"

describe "/admin/resources/bot_runs", :signed_in do
  let(:user) { create(:user, :admin) }
  let(:run) { create(:bot_run, status: "failed", comment: "Coupa: Lead Engineer", error: "Slack::Webhook::Error: Slack answered 404") }

  before { run }

  describe "GET /" do
    let(:request) { get "/admin/resources/bot_runs" }

    it { is_expected.to have_http_status(:ok) }

    context "as an engineer" do
      let(:user) { create(:user) }

      it { is_expected.to have_http_status(:not_found) }
    end
  end

  describe "GET /:id" do
    let(:request) { get "/admin/resources/bot_runs/#{run.id}" }

    it { is_expected.to have_http_status(:ok) }
  end

  it "keeps the log as the bots wrote it" do
    requests = [
      -> { post "/admin/resources/bot_runs", params: {bot_run: {comment: "Edited"}} },
      -> { patch "/admin/resources/bot_runs/#{run.id}", params: {bot_run: {comment: "Edited"}} },
      -> { delete "/admin/resources/bot_runs/#{run.id}" }
    ]

    requests.each do |request|
      expect { request.call }.not_to change { BotRun.pluck(:id, :comment) }
      expect(response).to have_http_status(:forbidden)
    end
  end
end
