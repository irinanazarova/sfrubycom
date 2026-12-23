require "rails_helper"

describe Recruiting::BaseController do
  controller(described_class) do
    def index
      render plain: "unchecked"
    end

    def show
      render plain: authorized_scope(Job.all).count.to_s
    end

    def edit
      authorize! current_recruiter
      render plain: "checked"
    end
  end

  before { cookies.signed[:session_token] = create(:recruiter).user.auth_token }

  it "raises when an action asks no policy" do
    expect { get :index }.to raise_error(ActionPolicy::UnauthorizedAction)
  end

  it "accepts an action that reads through a scope" do
    get :show, params: {id: 1}

    expect(response).to have_http_status(:ok)
  end

  it "accepts an action that asks for a permission" do
    get :edit, params: {id: 1}

    expect(response).to have_http_status(:ok)
  end
end
