require "rails_helper"

describe "/admin/impersonation", :signed_in do
  let_it_be(:admin) { create(:user, :admin) }
  let_it_be(:engineer) { create(:user, name: "Ada Lovelace") }
  let(:user) { admin }

  describe "POST /" do
    let(:params) { {user_id: engineer.id} }
    let(:request) { post "/admin/impersonation", params: }

    it "records who sees the site as whom" do
      expect { request }.to change { Impersonation.active.where(user: engineer, organizer: admin).count }.by(1)
      is_expected.to redirect_to("/my/profile")
    end

    it "opens the candidates of a recruiter" do
      params[:user_id] = create(:recruiter).user.id

      is_expected.to redirect_to("/recruiting/candidates")
    end

    it "stops the impersonation that was running" do
      request
      post("/admin/impersonation", params: {user_id: create(:user).id})

      expect(Impersonation.active.pluck(:user_id)).not_to include(engineer.id)
    end

    it "refuses another admin" do
      params[:user_id] = create(:user, :admin).id

      expect { request }.not_to change(Impersonation, :count)
      is_expected.to have_http_status(:forbidden)
    end

    context "as an engineer" do
      let(:user) { create(:user) }

      it "responds as if the page did not exist" do
        expect { request }.not_to change(Impersonation, :count)
        is_expected.to have_http_status(:not_found)
      end
    end
  end

  describe "DELETE /" do
    let(:request) { delete "/admin/impersonation" }

    before { post "/admin/impersonation", params: {user_id: engineer.id} }

    it "stops the impersonation and returns to the users in Avo" do
      expect { request }.to change(Impersonation.active, :count).by(-1)
      is_expected.to redirect_to("/admin/resources/users")
      expect(session[:impersonation_id]).to be_nil
    end
  end

  describe "the site as another person" do
    let(:recruiter) { create(:recruiter) }
    let(:candidate) { create(:introduction, :in_cabinet, job: create(:job, company: recruiter.company)) }

    before { post "/admin/impersonation", params: {user_id: recruiter.user_id} }

    it "opens the pages of the person and counts nothing" do
      expect { get "/recruiting/candidates/#{candidate.id}" }.not_to change(ProductEvent, :count)
      expect(response).to have_http_status(:ok)
    end

    it "refuses a change and says why" do
      expect { patch "/recruiting/candidates/#{candidate.id}", params: {candidate: {stage: "hired"}} }.not_to change { candidate.reload.attributes }
      expect(response).to redirect_to("/")
      expect(flash[:alert]).to be_present
    end

    it "cannot delete the account" do
      expect { delete "/my/account", params: {user_id: recruiter.user_id} }.not_to change(User, :count)
    end

    it "refuses the first change after its time, so that it does not land on the admin" do
      travel_to((Impersonation::TTL + 1.minute).from_now) do
        expect { patch "/my/profile", params: {user: {name: "Ada Lovelace"}} }.not_to change { admin.reload.name }
        expect(flash[:alert]).to be_present

        patch "/my/profile", params: {user: {name: "Olga"}}
        expect(admin.reload.name).to eq("Olga")
      end
    end

    it "refreshes the page after a refused form in a frame" do
      put "/my/jobs/#{candidate.job.slug}/marks/saved", headers: {"Turbo-Frame" => "marks", "Accept" => "text/vnd.turbo-stream.html"}

      expect(response.media_type).to eq("text/vnd.turbo-stream.html")
      expect(response.body).to include("action=\"refresh\"")
      expect(flash[:alert]).to be_present
    end

    it "keeps its record in Avo" do
      impersonation = Impersonation.last
      requests = [
        -> { post "/admin/resources/impersonations", params: {impersonation: {organizer_name: "Somebody Else"}} },
        -> { patch "/admin/resources/impersonations/#{impersonation.id}", params: {impersonation: {organizer_name: "Somebody Else"}} },
        -> { delete "/admin/resources/impersonations/#{impersonation.id}" }
      ]

      requests.each do |request|
        expect { request.call }.not_to change { Impersonation.pluck(:id, :organizer_name) }
        expect(response).to have_http_status(:forbidden)
      end
    end

    it "keeps the admin panel for the admin" do
      get "/admin/product"

      expect(response).to have_http_status(:ok)
    end

    it "ends after its time" do
      travel_to((Impersonation::TTL + 1.minute).from_now) { get "/recruiting/candidates" }

      expect(response).to have_http_status(:not_found)
    end

    it "ends when the organizer is no longer an admin" do
      User.where(id: admin.id).update_all(admin: false)
      get "/recruiting/candidates"

      expect(response).to have_http_status(:not_found)
    end

    it "ends when the person becomes an admin" do
      recruiter.user.update!(admin: true)
      get "/recruiting/candidates"

      expect(response).to have_http_status(:not_found)
    end

    it "does not go to another admin in the same browser" do
      sign_in(create(:user, :admin))
      get "/recruiting/candidates"

      expect(response).to have_http_status(:not_found)
    end

    it "falls back to the admin when the person is deleted" do
      recruiter.user.destroy!
      get "/my/account"

      expect(response).to have_http_status(:ok)
    end

    it "stops when the admin signs in again" do
      token = ERB::Util.url_encode(Auth::MagicLink.generate_for(admin))

      expect { get "/auth/magic_links/#{token}" }.to change(Impersonation.active, :count).by(-1)
    end

    it "lets the admin sign out" do
      expect { delete "/auth/sign_out" }.to change(Impersonation.active, :count).by(-1)

      expect(response).to redirect_to("/auth/sign_in")
      expect(session[:impersonation_id]).to be_nil
    end
  end
end
