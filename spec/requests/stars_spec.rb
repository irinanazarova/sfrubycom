require "rails_helper"

describe "/blog/:slug/star" do
  let(:blog_post) { create(:post, body: "https://github.com/matz/spinel") }
  let(:params) { {repository: "matz/spinel"} }
  let(:authorization) { instance_double(Github::Authorization, url: "https://github.com/login/oauth/authorize?state=x", token_for: "reader-token") }
  let(:client) { instance_double(Github::Client, star: true) }

  before do
    allow(Github::Authorization).to receive(:new).and_return(authorization)
    allow(Github::Client).to receive(:new).with(token: "reader-token").and_return(client)
  end

  describe "POST /" do
    let(:request) { post "/blog/#{blog_post.slug}/star", params: }

    it "leads to the repository while the GitHub app has no keys" do
      is_expected.to redirect_to("https://github.com/matz/spinel")
    end

    specify "with a repository that the post does not mention" do
      params[:repository] = "someone/else"

      is_expected.to have_http_status(:not_found)
    end

    context "with a draft" do
      let(:blog_post) { create(:post, :draft, body: "https://github.com/matz/spinel") }

      it { is_expected.to have_http_status(:not_found) }
    end

    context "with the GitHub app" do
      around { |ex| GithubConfig.with(stars_client_id: "id", stars_client_secret: "hidden", &ex) }

      it "asks GitHub for the reader's permission" do
        is_expected.to redirect_to("https://github.com/login/oauth/authorize?state=x")
        expect(client).not_to have_received(:star)
      end

      it "reloads a page that still thinks it has the permission" do
        post("/blog/#{blog_post.slug}/star", params:, as: :turbo_stream)

        expect(response).to redirect_to("/blog/#{blog_post.slug}")
      end

      context "when the reader has given permission" do
        let(:state) { "known-state" }

        before do
          allow(SecureRandom).to receive(:urlsafe_base64).and_return(state)
          post("/blog/#{blog_post.slug}/star", params:)
          get "/stars/callback", params: {code: "abc", state:}
        end

        it "stars the repository that the reader chose first" do
          expect(client).to have_received(:star).with("matz/spinel")
          expect(response).to redirect_to("/blog/#{blog_post.slug}")
        end

        it "stars in place after that" do
          post("/blog/#{blog_post.slug}/star", params:, as: :turbo_stream)

          expect(response).to have_http_status(:ok)
          expect(response.media_type).to eq("text/vnd.turbo-stream.html")
          expect(response.body).to include("data-starred")
          expect(client).to have_received(:star).twice
        end

        it "asks again once the permission ended" do
          allow(client).to receive(:star).and_raise(Github::Client::Unauthorized)
          post("/blog/#{blog_post.slug}/star", params:)
          expect(response).to redirect_to("/blog/#{blog_post.slug}")

          post("/blog/#{blog_post.slug}/star", params:)
          expect(response).to redirect_to("https://github.com/login/oauth/authorize?state=x")
        end
      end
    end
  end

  describe "GET /stars/callback" do
    around { |ex| GithubConfig.with(stars_client_id: "id", stars_client_secret: "hidden", &ex) }

    let(:request) { get "/stars/callback", params: {code: "abc", state: "forged"} }

    it "stars nothing for a request that this site did not start" do
      is_expected.to redirect_to("/blog")
      expect(client).not_to have_received(:star)
    end

    it "stars nothing when the state differs" do
      post("/blog/#{blog_post.slug}/star", params:)

      is_expected.to redirect_to("/blog")
      expect(client).not_to have_received(:star)
    end

    it "stars nothing when the post is a draft again" do
      allow(SecureRandom).to receive(:urlsafe_base64).and_return("known-state")
      post("/blog/#{blog_post.slug}/star", params:)
      blog_post.unpublish
      get "/stars/callback", params: {code: "abc", state: "known-state"}

      expect(response).to have_http_status(:not_found)
      expect(client).not_to have_received(:star)
    end

    it "returns to the post when the reader declines" do
      allow(SecureRandom).to receive(:urlsafe_base64).and_return("known-state")
      post("/blog/#{blog_post.slug}/star", params:)
      get "/stars/callback", params: {error: "access_denied", state: "known-state"}

      expect(response).to redirect_to("/blog/#{blog_post.slug}")
      expect(client).not_to have_received(:star)
    end
  end
end
