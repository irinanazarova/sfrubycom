require "rails_helper"

{
  "/conference-2025" => [:moved_permanently, "/schedule-2025"],
  "/2025" => [:moved_permanently, "/schedule-2025"],
  "/schedule-2026" => [:moved_permanently, "/2026#schedule"],
  "/conference-2026" => [:moved_permanently, "/2026"],
  "/register" => [:moved_permanently, "https://lu.ma/sfruby"],
  "/slack" => [:found, CommunityConfig.slack_url],
  "/talks" => [:moved_permanently, "/videos"],
  "/talks/rails-at-scale" => [:moved_permanently, "/videos"],
  "/startup-demos" => [:moved_permanently, "/startups"],
  "/news/2026-03" => [:found, "/"],
  "/schedule" => [:found, "/2026#schedule"],
  "/speakers" => [:found, "/speakers-2026"],
  "/sponsors" => [:found, "/sponsor-2027"],
  "/meetup-2026-06" => [:moved_permanently, "/meetup"],
  "/lunch" => [:moved_permanently, "/2026"],
  "/dining" => [:moved_permanently, "/schedule-2025"],
  "/wifi" => [:moved_permanently, "/schedule-2025"],
  "/team" => [:found, "/"],
  "/manager" => [:found, "/"],
  "/og/conference.png" => [:moved_permanently, "/og/conference-2026.png"],
  "/og/sponsor.png" => [:moved_permanently, "/og/sponsor-2026.png"]
}.each do |path, (status, location)|
  describe path do
    describe "GET /" do
      let(:request) { get path }

      it { is_expected.to have_http_status(status).and redirect_to(location) }
    end
  end
end

describe "/jobs/" do
  describe "GET /" do
    let(:params) { {} }
    let(:request) { get "/jobs/", params: }

    it { is_expected.to have_http_status(:moved_permanently).and redirect_to("/jobs") }

    specify "?level=entry" do
      params[:level] = "entry"

      is_expected.to redirect_to("/jobs?level=entry")
    end
  end
end

describe "//evil.example/" do
  describe "GET /" do
    let(:request) { get "http://localhost//evil.example/" }

    it "stays on this site" do
      is_expected.to redirect_to("http://localhost/evil.example")
    end
  end
end

describe "/jobs" do
  describe "GET /" do
    let(:request) { get "/jobs", params: {level: "entry"} }

    context "on the www host" do
      before { host! "www.localhost" }

      it { is_expected.to have_http_status(:moved_permanently).and redirect_to("http://localhost:3000/jobs?level=entry") }
    end
  end
end
