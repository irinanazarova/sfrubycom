require "rails_helper"

describe ApplicationController do
  context "Authenticated" do
    controller do
      before_action :authenticate!, only: :show

      def index
        render plain: current_user&.name.to_s
      end

      def show
        render plain: "secret"
      end
    end

    before { routes.draw { resources :anonymous, only: %i[index show] } }

    it "is public by default" do
      get :index

      expect(response).to have_http_status(:ok)
      expect(response.body).to eq("")
    end

    it "knows the signed-in user" do
      user = create(:user, name: "Carol")
      cookies.signed[:session_token] = user.auth_token

      get :index

      expect(response.body).to eq("Carol")
    end

    it "sends guests to sign in where an action requires it" do
      get :show, params: {id: 1}

      expect(response).to redirect_to("/auth/sign_in")
      expect(session[:redirect_on_auth]).to eq("/anonymous/1")
    end
  end

  context "Canonicalized" do
    controller do
      def index
        render plain: canonical_url
      end
    end

    it "gives the canonical URL of the page without the query" do
      get :index, params: {level: "entry", utm_source: "slack"}

      expect(response.body).to eq("http://localhost:3000/anonymous")
    end

    it "keeps every response of another host out of search indexes" do
      get :index

      expect(response.headers["x-robots-tag"]).to eq("noindex, nofollow")
    end

    it "lets search engines index the canonical host" do
      request.host = "localhost"

      get :index

      expect(response.headers["x-robots-tag"]).to be_nil
    end
  end
end
