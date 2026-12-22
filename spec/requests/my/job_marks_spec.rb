require "rails_helper"

describe "/my/job_marks", :signed_in do
  let(:job) { create(:job) }

  describe "POST /" do
    let(:form_params) { {job_slug: job.slug, kind: "applied"} }
    let(:request) { post "/my/job_marks", params: {job_mark: form_params} }

    specify do
      expect { request }.to change(user.job_marks.applied.where(job:), :count).by(1)
      is_expected.to have_http_status(:ok)
    end

    it "keeps one mark after a double click" do
      create(:job_mark, user:, job:, kind: "applied")

      expect { request }.not_to change(JobMark, :count)
    end

    it "refuses a job that is off the board" do
      form_params[:job_slug] = create(:job, :held).slug

      is_expected.to have_http_status(:not_found)
    end
  end

  describe "DELETE /:id" do
    it "removes only a mark of the person" do
      mine = create(:job_mark, user:, job:)
      other = create(:job_mark, job:)

      expect { delete "/my/job_marks/#{mine.id}" }.to change(user.job_marks, :count).by(-1)
      delete "/my/job_marks/#{other.id}"

      expect(response).to have_http_status(:not_found)
    end
  end
end
