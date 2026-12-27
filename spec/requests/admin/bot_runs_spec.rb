require "rails_helper"

describe "/admin/resources/bot_runs", :signed_in do
  let(:user) { create(:user, :admin) }
  let(:run) { create(:bot_run, status: "failed", comment: "Coupa: Lead Engineer", error: "Slack::Webhook::Error: Slack answered 404") }

  before { run }

  describe "GET /" do
    let(:request) { get "/admin/resources/bot_runs" }

    it { is_expected.to have_http_status(:ok) }

    it "lists the newest run first, and shortens a long error" do
      newer = create(:bot_run, status: "failed", error: "Timeout #{"x" * 500}", created_at: 1.minute.from_now)
      request
      row_ids = Nokogiri::HTML(response.body).css("tr[data-record-id]").pluck("data-record-id")

      expect(row_ids).to eq([newer.id, run.id].map(&:to_s))
      expect(response.body).not_to include("x" * 200)
    end

    it "filters by the bot and by the status" do
      other = create(:bot_run, bot: "job_review")
      {Avo::Resources::BotRun::BotFilter => "job_review", Avo::Resources::BotRun::StatusFilter => "running"}.each do |filter, value|
        get "/admin/resources/bot_runs", params: {encoded_filters: Avo::Filters::BaseFilter.encode_filters({filter.to_s => value})}
        row_ids = Nokogiri::HTML(response.body).css("tr[data-record-id]").map { it["data-record-id"] }

        expect(row_ids).to eq([other.id.to_s])
      end
    end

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
