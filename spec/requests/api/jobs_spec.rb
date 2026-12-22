require "rails_helper"

describe "/api/jobs" do
  let(:headers) { {"Authorization" => "Bearer #{create(:api_token).plain_token}"} }

  let_it_be(:company) { create(:company) }

  describe "POST /" do
    let(:form_params) { {slug: "rails-engineer-acme", company_id: company.id, title: "Rails Engineer", url: "https://jobs.example.com/acme/1", chips: ["Backend", "Hotwire"]} }
    let(:params) { {attributes: form_params} }
    let(:request) { post "/api/jobs", params:, headers:, as: :json }

    it "proposes a job for review, with its chips" do
      expect { request }.to change(Job, :count).by(1)
      is_expected.to have_http_status(:created)
      expect(Job.last).to have_attributes(status: "pending_review", chips: ["Backend", "Hotwire"])
      expect(Job.last.revisions.last).to have_attributes(action: "create")
    end

    specify "with a status" do
      form_params[:status] = "live"

      expect { request }.not_to change(Job, :count)
      is_expected.to have_http_status(:unprocessable_content)
    end
  end

  describe "PATCH /:slug" do
    let_it_be(:job) { create(:job, company:) }

    let(:form_params) { {salary: "$180K - $220K"} }
    let(:params) { {attributes: form_params} }
    let(:request) { patch "/api/jobs/#{job.slug}", params:, headers:, as: :json }

    specify do
      expect { request }.to change { job.reload.salary }.to("$180K - $220K")
    end

    {
      "text in place of a list" => {chips: "Hotwire"},
      "a list in a list" => {chips: [["Hotwire"]]},
      "an object in a list" => {chips: [{name: "Hotwire"}]},
      "a list in place of text" => {title: ["Urgent"]},
      "a number in place of a date" => {posted_on: 20261220},
      "text in place of a date" => {posted_on: "soon"},
      "a day that does not exist" => {posted_on: "2026-02-31"},
      "a date in another order" => {posted_on: "10/11/12"},
      "text in place of a number" => {company_id: "gusto"},
      "text in place of a yes or no" => {featured: "maybe"},
      "an object in place of text" => {title: {en: "Urgent"}}
    }.each do |malformation, malformed_params|
      specify "with #{malformation}" do
        form_params.merge!(malformed_params)

        expect { request }.not_to change { job.reload.salary }
        is_expected.to have_http_status(:unprocessable_content)
        expect(response.parsed_body["error"]).to start_with("Malformed: #{malformed_params.keys.first}")
      end
    end

    specify "with the values as text, as the CLI sends them" do
      form_params.merge!(posted_on: "2026-12-20", featured: "true", company_id: company.id.to_s, entry_level: "")

      is_expected.to have_http_status(:ok)
      expect(job.reload).to have_attributes(posted_on: Date.new(2026, 12, 20), featured: true)
    end

    specify "with an empty list" do
      job.update!(chips: ["Hotwire"])
      form_params[:chips] = []

      expect { request }.to change { job.reload.chips }.to([])
    end
  end
end
