require "rails_helper"

describe "/recruiting/jobs", :signed_in do
  let(:recruiter) { create(:recruiter) }
  let(:user) { recruiter.user }
  let(:company) { recruiter.company }
  let(:careers_page) { "https://careers.#{company.domains.first.domain}" }
  let(:form_params) do
    {title: "Rails Engineer", location: "San Francisco, CA", employment_type: "Full-time", salary: "", description: "Build payroll.",
     url: "#{careers_page}/jobs/42", tracking_query: "", ruby_requirement: "required"}
  end

  describe "GET /" do
    let(:request) { get "/recruiting/jobs" }

    before { create(:job, company:, gone_from_board_at: Time.current) }

    it { is_expected.to have_http_status(:ok) }

    it "lists the jobs that the policy gives" do
      expect { request }.to have_authorized_scope(:active_record_relation).with(Recruiting::JobPolicy)
    end

    context "N+1", :n_plus_one do
      populate { |n| create_list(:job, n, company:) }

      specify { expect { get "/recruiting/jobs" }.to perform_constant_number_of_queries }
    end

    context "as an engineer" do
      let(:user) { create(:user) }

      it { is_expected.to have_http_status(:not_found) }
    end

    it "is closed for a removed recruiter" do
      recruiter.remove

      is_expected.to have_http_status(:forbidden)
    end
  end

  describe "GET /new" do
    let(:request) { get "/recruiting/jobs/new" }

    it { is_expected.to have_http_status(:ok) }
  end

  describe "GET /:slug/edit" do
    let(:job) { create(:job, company:) }
    let(:request) { get "/recruiting/jobs/#{job.slug}/edit" }

    it { is_expected.to have_http_status(:ok) }

    context "with a job of the company that is off the board" do
      let(:job) { create(:job, :pending_review, company:) }

      it { is_expected.to have_http_status(:not_found) }
    end

    context "with a job of another company" do
      let(:job) { create(:job) }

      it { is_expected.to have_http_status(:not_found) }
    end
  end

  describe "POST /" do
    let(:request) { post "/recruiting/jobs", params: {job: form_params} }

    before { create(:user, :admin) }

    it "asks the policy about the new job" do
      expect { request }.to be_authorized_to(:create?, instance_of(Job)).with(Recruiting::JobPolicy)
    end

    it "adds nothing when the policy refuses" do
      allow_any_instance_of(Recruiting::JobPolicy).to receive(:create?).and_return(false)

      expect { request }.not_to change(Job, :count)
      is_expected.to have_http_status(:forbidden)
    end

    it "adds nothing for a removed recruiter" do
      recruiter.remove

      expect { request }.not_to change(Job, :count)
      is_expected.to have_http_status(:forbidden)
    end

    it "puts the job on the board and tells the organizers" do
      expect { request }.to change(company.jobs.listed, :count).by(1).and have_enqueued_mail(RecruiterMailer, :job_added)
      expect(company.jobs.last).to have_attributes(ruby_requirement: "required", salary: nil, slug: "rails-engineer-#{company.slug}")
      expect(company.jobs.last.revisions.sole).to have_attributes(user:, author_name: user.name, action: "create")
      is_expected.to redirect_to("/recruiting/jobs")
    end

    {
      "without the answer about Ruby" => {ruby_requirement: ""},
      "without a description" => {description: ""},
      "with a link to another site" => {url: "https://elsewhere.example/jobs/42"},
      "with a link that only looks like the company" => {url: "https://elsewhere.example/?careers.company.example"},
      "with an address in place of a link" => {url: "mailto:bad"},
      "with a script in the link" => {url: "javascript:alert(1)"}
    }.each do |context_name, changes|
      it "refuses a job #{context_name}" do
        form_params.merge!(changes)

        expect { request }.not_to change(Job, :count)
        is_expected.to have_http_status(:unprocessable_content)
      end
    end

    it "ignores the placement, which organizers decide" do
      form_params[:featured] = "1"
      request

      expect(company.jobs.last).not_to be_featured
    end

    it "refuses a posting that is on the board" do
      create(:job, company:, url: "#{careers_page}/jobs/42/?ref=a")

      expect { request }.not_to change(Job, :count)
      is_expected.to have_http_status(:unprocessable_content)
    end

    it "takes the job that we know and that is off the board" do
      proposed = create(:job, :pending_review, company:, url: "#{careers_page}/jobs/42")

      expect { request }.not_to change(Job, :count)
      expect(proposed.reload).to have_attributes(status: "live", title: "Rails Engineer")
    end

    it "refuses a link to the board of another company" do
      create(:job_board, kind: "greenhouse", org: "other", company: create(:company))
      form_params[:url] = "https://job-boards.greenhouse.io/other/jobs/1"

      expect { request }.not_to change(Job, :count)
      is_expected.to have_http_status(:unprocessable_content)
    end
  end

  describe "PATCH /:slug" do
    let(:job) { create(:job, company:, board_posting_id: "7", url: "https://job-boards.greenhouse.io/known/jobs/7") }
    let(:form_params) { {title: "Senior Rails Engineer", tracking_query: "utm_source=sfruby&utm_campaign=winter"} }
    let(:request) { patch "/recruiting/jobs/#{job.slug}", params: {job: form_params} }

    it "saves the change with its author" do
      expect { request }.to change { job.reload.title }.to("Senior Rails Engineer")
      expect(job).to have_attributes(board_posting_id: "7", tracking_query: "utm_source=sfruby&utm_campaign=winter")
      expect(job.revisions.sole.user).to eq(user)
    end

    it "forgets the posting when the link leads to another one" do
      create(:job_board, kind: "greenhouse", org: "known", company:)
      form_params[:url] = "https://job-boards.greenhouse.io/known/jobs/8"

      expect { request }.to change { job.reload.board_posting_id }.to(nil)
    end

    it "remembers the posting when the link moves to the site of the company, so the scan does not propose it again" do
      form_params[:url] = "#{careers_page}/jobs/rails-engineer"

      expect { request }.to change { job.reload.url }
      expect(job.board_posting_id).to eq("7")
    end

    it "learns the posting of a job that the recruiter added, when its link moves" do
      job.update!(board_posting_id: nil)
      form_params[:url] = "#{careers_page}/jobs/rails-engineer"

      expect { request }.to change { job.reload.board_posting_id }.to("7")
    end

    it "refuses the link of another job on the board" do
      form_params[:url] = create(:job, company:, url: "#{careers_page}/jobs/43").url

      expect { request }.not_to change { job.reload.url }
      is_expected.to have_http_status(:unprocessable_content)
    end

    it "refuses a tag that is not a tag" do
      form_params[:tracking_query] = "<script>"

      is_expected.to have_http_status(:unprocessable_content)
    end

    context "with a job of another company" do
      let(:job) { create(:job) }

      it { is_expected.to have_http_status(:not_found) }
    end
  end

  describe "DELETE /:slug" do
    let(:job) { create(:job, company:) }
    let(:request) { delete "/recruiting/jobs/#{job.slug}" }

    it "takes the job off the board and keeps the record" do
      expect { request }.to change { job.reload.status }.to("archived")
      expect(job.revisions.sole.user).to eq(user)
      is_expected.to redirect_to("/recruiting/jobs")
    end

    context "with a job of another company" do
      let(:job) { create(:job) }

      it "keeps the job" do
        expect { request }.not_to change { job.reload.status }
        is_expected.to have_http_status(:not_found)
      end
    end
  end
end
