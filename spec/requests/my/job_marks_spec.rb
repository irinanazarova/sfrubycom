require "rails_helper"

describe "/my/jobs/:job_slug/marks", :signed_in do
  let(:job) { create(:job) }
  let(:headers) { {"Turbo-Frame" => "marks"} }

  describe "PUT /:kind" do
    let(:request) { put "/my/jobs/#{job.slug}/marks/applied", headers: }

    specify do
      expect { request }.to change(user.job_marks.applied.where(job:), :count).by(1)
      is_expected.to have_http_status(:ok)
    end

    it "keeps one mark after a double click" do
      create(:job_mark, user:, job:, kind: "applied")

      expect { request }.not_to change(JobMark, :count)
    end

    it "takes a job that left the board while the page was open" do
      job.archive!(reason: "The posting closed")

      is_expected.to have_http_status(:ok)
    end

    it "refuses an unknown kind" do
      expect { put "/my/jobs/#{job.slug}/marks/liked", headers: }.not_to change(JobMark, :count)
      expect(response).to have_http_status(:unprocessable_content)
    end

    it "refuses a job that was never on the board" do
      put "/my/jobs/#{create(:job, :held).slug}/marks/saved", headers: headers

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "DELETE /:kind" do
    let(:request) { delete "/my/jobs/#{job.slug}/marks/saved", headers: }

    before { create(:job_mark, job:) }

    it "removes only the mark of the person" do
      create(:job_mark, user:, job:)

      expect { request }.to change(user.job_marks, :count).by(-1).and change(JobMark, :count).by(-1)
      is_expected.to have_http_status(:ok)
    end

    it "is fine with a mark that another tab removed" do
      is_expected.to have_http_status(:ok)
    end

    context "without a frame" do
      let(:headers) { {} }

      it { is_expected.to redirect_to("/my/jobs") }
    end
  end
end
