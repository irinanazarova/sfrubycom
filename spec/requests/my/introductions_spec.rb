require "rails_helper"

describe "/my/introductions", :signed_in do
  let(:user) { create(:user, :with_profile) }

  before { user.profile.update!(headline: "Rails engineer") }

  describe "GET /" do
    let(:request) { get "/my/introductions" }

    it { is_expected.to have_http_status(:ok) }

    context "N+1", :n_plus_one do
      populate { |n| create_list(:introduction, n, user:) }

      specify { expect { get "/my/introductions" }.to perform_constant_number_of_queries }
    end
  end

  describe "DELETE /:id" do
    let(:introduction) { create(:introduction, user:) }
    let(:request) { delete "/my/introductions/#{introduction.id}" }

    specify do
      expect { request }.to change { introduction.reload.status }.to("withdrawn")
      is_expected.to redirect_to("/my/introductions")
    end

    context "with an introduction of another person" do
      let(:introduction) { create(:introduction) }

      it { is_expected.to have_http_status(:not_found) }
    end
  end

  describe "PATCH /:id/outcome" do
    let(:introduction) { create(:introduction, :passed_on, user:) }
    let(:form_params) { {reported_outcome: "talked"} }
    let(:request) { patch "/my/introductions/#{introduction.id}/outcome", params: {introduction: form_params} }

    specify do
      expect { request }.to change { introduction.reload.reported_outcome }.to("talked")
      is_expected.to redirect_to("/my/introductions")
    end

    it "takes only an answer it knows" do
      form_params[:reported_outcome] = "ghosted"

      is_expected.to have_http_status(:unprocessable_content)
    end

    it "keeps the answer when a blank one arrives" do
      introduction.report_outcome("hired")
      form_params[:reported_outcome] = ""

      is_expected.to have_http_status(:unprocessable_content)
      expect(introduction.reload).to be_reported_hired
    end

    context "with a request that waits" do
      let(:introduction) { create(:introduction, user:) }

      it { is_expected.to have_http_status(:not_found) }
    end
  end
end

describe "/my/jobs/:job_slug/introductions", :signed_in do
  let(:user) { create(:user, :with_profile).tap { it.profile.update!(headline: "Rails engineer") } }
  let(:job) { create(:job) }

  describe "GET /new" do
    let(:request) { get "/my/jobs/#{job.slug}/introductions/new" }

    it { is_expected.to have_http_status(:ok) }

    context "when the company has a recruiter here" do
      before { create(:recruiter, company: create(:company_domain, company: job.company).company) }

      it { is_expected.to have_http_status(:ok) }
    end

    context "without a profile" do
      let(:user) { create(:user) }

      it { is_expected.to have_http_status(:ok) }
    end
  end

  describe "POST /" do
    let(:form_params) { {note: "I know Hotwire", contact_email: user.email, shares_attendance: "1"} }
    let(:request) { post "/my/jobs/#{job.slug}/introductions", params: {introduction: form_params} }

    before { create(:user, :admin) }

    specify do
      expect { request }.to change(user.introductions.requested.where(job:, shares_attendance: true), :count).by(1)
        .and have_enqueued_mail(IntroductionMailer, :requested)
      is_expected.to redirect_to("/my/introductions")
    end

    context "when the company has a recruiter here" do
      before { create(:recruiter, company: create(:company_domain, company: job.company).company) }

      it "keeps the first introduction of a person for an organizer" do
        expect { request }.to change(user.introductions.requested, :count).by(1)
          .and have_enqueued_mail(IntroductionMailer, :requested)
      end

      it "keeps the next one too while no organizer passed one on" do
        create(:introduction, user:)

        expect { request }.to change(user.introductions.requested, :count).by(1)
      end

      it "passes the introduction of a person who was introduced before on at once" do
        create(:introduction, :passed_on, user:).withdraw

        expect { request }.to change(job.company.candidates, :count).by(1)
        expect { request }.not_to have_enqueued_mail
      end
    end

    it "refuses an address of someone else" do
      form_params[:contact_email] = "someone@example.com"

      is_expected.to have_http_status(:unprocessable_content)
    end

    it "refuses a second request for the same job" do
      create(:introduction, user:, job:)

      expect { request }.not_to change(Introduction, :count)
      is_expected.to have_http_status(:unprocessable_content)
    end
  end
end
