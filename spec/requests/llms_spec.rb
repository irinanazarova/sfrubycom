require "rails_helper"

describe "/llms.txt" do
  describe "GET /" do
    let(:request) { get "/llms.txt" }

    let_it_be(:conference) { create(:conference, year: 2027, starts_on: 1.year.from_now.to_date) }

    it "links the Markdown twin of every page that has one" do
      is_expected.to have_http_status(:ok)
      expect(response.media_type).to eq("text/markdown")
      expect(response.body).to start_with("# SF Ruby\n")
      expect(response.body).to include(*SitePage.twinned.map { "(http://localhost:3000#{it.markdown_path})" })
    end
  end
end

describe "/llms-full.txt" do
  describe "GET /" do
    let(:request) { get "/llms-full.txt" }

    let_it_be(:conference_2027) { create(:conference, year: 2027, starts_on: Date.new(2027, 9, 9)) }
    let_it_be(:conference_2026) { create(:conference, year: 2026, starts_on: Date.new(2026, 9, 9)) }
    let_it_be(:job) { create(:job, company: create(:company, name: "Ruby & Rails Co")) }

    it "joins the Markdown twins" do
      is_expected.to have_http_status(:ok)
      expect(response.media_type).to eq("text/markdown")
      expect(response.body).to include(*SitePage.twinned.map { "<!-- http://localhost:3000#{it.markdown_path} -->" })
      expect(response.body).to include("at Ruby & Rails Co")
    end

    it "leaves out a twin that fails, and reports it" do
      conference_2026.destroy
      allow(Rails.error).to receive(:report).and_call_original

      is_expected.to have_http_status(:ok)
      expect(Rails.error).to have_received(:report).with(an_instance_of(ActiveRecord::RecordNotFound), any_args).twice
      expect(response.body).to include("<!-- http://localhost:3000/jobs.md -->")
      expect(response.body).not_to include("<!-- http://localhost:3000/sponsor-2026.md -->", "<!-- http://localhost:3000/2026.md -->")
    end
  end
end
