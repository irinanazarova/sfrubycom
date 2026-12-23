require "rails_helper"

describe "/my/jobs", :signed_in do
  describe "GET /" do
    let(:request) { get "/my/jobs" }

    it { is_expected.to have_http_status(:ok) }

    context "N+1", :n_plus_one do
      populate do |n|
        create_list(:job, n).each { |job| JobMark::KINDS.each { |kind| create(:job_mark, user:, job:, kind:) } }
        create(:job_mark, user:, job: create(:job, :archived, company: nil))
      end

      specify { expect { get "/my/jobs" }.to perform_constant_number_of_queries }
    end
  end
end
