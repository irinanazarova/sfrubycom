require "rails_helper"

describe "/recruiting/candidates", :signed_in do
  let(:recruiter) { create(:recruiter) }
  let(:user) { recruiter.user }
  let!(:job) { create(:job, company: recruiter.company) }
  let(:candidate) { create(:introduction, :in_cabinet, job:) }

  describe "GET /" do
    let(:request) { get "/recruiting/candidates" }

    it { is_expected.to have_http_status(:ok) }

    it "lists only the candidates of the company" do
      candidate.user.update!(name: "Ada Lovelace")
      create(:introduction, :in_cabinet).user.update!(name: "Grace Hopper")

      is_expected.to have_http_status(:ok)
      expect(response.body).to include("Ada Lovelace")
      expect(response.body).not_to include("Grace Hopper")
    end

    it "is closed for a removed recruiter" do
      recruiter.remove

      is_expected.to have_http_status(:forbidden)
    end

    context "as an engineer" do
      let(:user) { create(:user) }

      it { is_expected.to have_http_status(:not_found) }
    end

    context "N+1", :n_plus_one do
      populate { |n| create_list(:introduction, n, :in_cabinet, job:) }

      specify { expect { get "/recruiting/candidates" }.to perform_constant_number_of_queries }
    end
  end

  describe "GET /:id" do
    let(:request) { get "/recruiting/candidates/#{candidate.id}" }

    it "counts the view" do
      expect { request }.to change(user.product_events.candidate_views.where(subject: candidate), :count).by(1)
      is_expected.to have_http_status(:ok)
    end

    it "hides a person who withdrew" do
      candidate.withdraw

      is_expected.to have_http_status(:not_found)
    end

    context "with a request that waits for an organizer" do
      let(:candidate) { create(:introduction, job:) }

      it { is_expected.to have_http_status(:not_found) }
    end

    context "with an introduction that went out by email" do
      let(:candidate) { create(:introduction, :passed_on, job:) }

      it { is_expected.to have_http_status(:not_found) }
    end

    context "with a candidate of another company" do
      let(:candidate) { create(:introduction, :in_cabinet) }

      it { is_expected.to have_http_status(:not_found) }
    end
  end

  describe "PATCH /:id" do
    let(:form_params) { {stage: "interviewing", company_note: "Call on Monday"} }
    let(:request) { patch "/recruiting/candidates/#{candidate.id}", params: {candidate: form_params} }

    specify do
      expect { request }.to change { candidate.reload.stage }.to("interviewing")
      expect(candidate.stage_changes.sole.user).to eq(user)
      is_expected.to redirect_to("/recruiting/candidates/#{candidate.id}")
    end

    it "moves the stage and leaves the note alone" do
      candidate.update!(company_note: "Call on Monday")
      form_params.delete(:company_note)

      expect { request }.to change { candidate.reload.stage }.to("interviewing")
      expect(candidate.company_note).to eq("Call on Monday")
    end

    it "keeps the note that a colleague saved after the page opened" do
      form_params.replace(company_note: "Mine", note_version: candidate.company_note_version)
      candidate.update!(company_note: "Theirs")

      expect { request }.not_to change { candidate.reload.company_note }
      is_expected.to have_http_status(:unprocessable_content)
    end

    context "with a candidate of another company" do
      let(:candidate) { create(:introduction, :in_cabinet) }

      it "keeps the stage" do
        expect { request }.not_to change { candidate.reload.stage }
        is_expected.to have_http_status(:not_found)
      end
    end

    it "refuses a stage that does not exist" do
      form_params[:stage] = "ghosted"

      is_expected.to have_http_status(:unprocessable_content)
    end
  end
end
