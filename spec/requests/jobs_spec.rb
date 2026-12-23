require "rails_helper"

describe "/jobs" do
  describe "GET /post" do
    let(:request) { get "/jobs/post" }

    it { is_expected.to redirect_to("/jobs") }
  end

  describe "GET /" do
    let(:params) { {} }
    let(:request) { get "/jobs", params: }

    it { is_expected.to have_http_status(:ok) }

    context "with a signed-in person", :signed_in do
      it "counts one visit a day, and no prefetch" do
        get "/jobs", headers: {"X-Sec-Purpose" => "prefetch"}
        expect(ProductEvent.count).to eq(0)

        2.times { get "/jobs" }
        expect(user.product_events.sole.name).to eq("visit")
      end

      it "shows the board when the visit cannot be saved" do
        allow(ProductEvent).to receive(:record_visit).and_raise(ActiveRecord::StatementTimeout)

        get "/jobs"

        expect(response).to have_http_status(:ok)
      end
    end

    context "with jobs" do
      before do
        create(:job, company: create(:company, :with_logo, industry: "Fintech", growth_stage: "growth"))
        create(:job, title: "Software Engineer, New Grad", location: "San Francisco, CA", salary: nil)
      end

      it { is_expected.to have_http_status(:ok) }

      specify "?level=entry&salary=150&q=rails" do
        params.merge!(level: "entry", salary: "150", q: "rails")

        is_expected.to have_http_status(:ok)
      end
    end

    context "N+1", :n_plus_one do
      populate do |n|
        create_list(:company, n, :with_logo, industry: "Fintech").each do |company|
          create(:job, company:)
          create(:sponsorship, company:)
        end
      end

      specify do
        expect { get "/jobs" }.to perform_constant_number_of_queries
      end

      context "with a signed-in person", :signed_in do
        before { Job.find_each { |job| create(:job_mark, user:, job:) } }

        specify { expect { get "/jobs" }.to perform_constant_number_of_queries }
      end

      specify "/jobs.md" do
        expect { get "/jobs.md" }.to perform_constant_number_of_queries
      end
    end
  end
end
