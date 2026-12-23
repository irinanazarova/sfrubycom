require "rails_helper"

describe "Guest cache" do
  let(:cached_for_a_minute) { "max-age=0, public, s-maxage=60" }

  before { host! AppConfig.canonical_host }

  context "with the sample site" do
    before_all { Rails.application.load_seed }

    SitePage.all.map(&:path).each do |path|
      it "keeps #{path} for a minute, apart from visitors with cookies" do
        get path

        expect(response).to have_http_status(:ok)
        expect(response.headers["cache-control"]).to eq(cached_for_a_minute)
        expect(response.headers["vary"]).to include("Cookie")
        expect(response.headers["set-cookie"]).to be_blank
      end
    end
  end

  describe "GET /jobs" do
    let(:params) { {} }
    let(:request) { get "/jobs", params: }

    it "never keeps the page of a signed-in user" do
      sign_in(user)

      expect { request }.to change { ProductEvent.where(user:).count }.by(1)
      is_expected.to have_http_status(:ok)
      expect(response.headers["cache-control"]).to include("private")
    end

    it "never keeps the page of a visitor with any cookie" do
      cookies[:visited] = "yes"

      is_expected.to have_http_status(:ok)
      expect(response.headers["cache-control"]).to include("private")
    end

    it "does not fill the cache with filtered boards" do
      params[:level] = "entry"

      is_expected.to have_http_status(:ok)
      expect(response.headers["cache-control"]).to include("private")
    end

    it "does not keep the noindex page of another host" do
      host! "preview.example.com"

      is_expected.to have_http_status(:ok)
      expect(response.headers["cache-control"]).to include("private")
    end
  end

  describe "GET /blog/:slug" do
    let(:post) { create(:post, published_at: nil) }
    let(:request) { get "/blog/#{post.slug}" }

    it "does not keep the 404 page of a draft" do
      is_expected.to have_http_status(:not_found)
      expect(response.headers["cache-control"].to_s).not_to include("public")
    end
  end
end
