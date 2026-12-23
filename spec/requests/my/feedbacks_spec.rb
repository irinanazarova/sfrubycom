require "rails_helper"

describe "/my/feedback", :signed_in do
  describe "GET /new" do
    let(:request) { get "/my/feedback/new", params: {page: "/jobs"} }

    it { is_expected.to have_http_status(:ok) }
  end

  describe "POST /" do
    let(:form_params) { {kind: "idea", message: "Show the team size", page: "/jobs"} }
    let(:request) { post "/my/feedback", params: {feedback: form_params} }

    specify do
      expect { request }.to change(user.feedbacks.idea.where(audience: "engineer", page: "/jobs"), :count).by(1)
      is_expected.to redirect_to("/my/jobs")
    end

    it "needs a message" do
      form_params[:message] = " "

      is_expected.to have_http_status(:unprocessable_content)
    end
  end
end

describe "/my/feedback_answers", :signed_in do
  describe "GET /new" do
    let(:request) { get "/my/feedback_answers/new" }

    it { is_expected.to have_http_status(:ok) }
  end

  describe "POST /" do
    let(:form_params) { {first_use: "Yes", missing: ""} }
    let(:request) { post "/my/feedback_answers", params: {feedback_answers: form_params} }

    specify do
      expect { request }.to change(user.feedbacks.answer, :count).by(1)
      is_expected.to redirect_to("/my/jobs")
    end

    it "shows the form again without an answer" do
      form_params[:first_use] = ""

      is_expected.to have_http_status(:unprocessable_content)
    end
  end
end
