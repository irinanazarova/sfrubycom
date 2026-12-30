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

    context "with the AI crawler of Meta" do
      let(:user_agent) { "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36 (compatible; meta-externalagent/1.1 (+https://developers.facebook.com/docs/sharing/webmasters/crawler))" }
      let(:path) { "/jobs" }
      let(:request) { get path, params:, headers: {"User-Agent" => user_agent} }

      it { is_expected.to have_http_status(:ok) }

      Job::Board::PARAMS.each do |param|
        specify "?#{param}=" do
          params[param] = "remote"

          is_expected.to have_http_status(:forbidden)
        end
      end

      context "with a session", :signed_in do
        it "refuses a filtered board before it reads the database" do
          get "/jobs"
          params[:geo] = "sf-bay"
          queries = []

          ActiveSupport::Notifications.subscribed(->(event) { queries << event.payload[:sql] }, "sql.active_record") { request }

          expect(response).to have_http_status(:forbidden)
          expect(queries).to be_empty
        end
      end

      specify "?level=entry" do
        params[:level] = "entry"

        is_expected.to have_http_status(:ok)
      end

      specify "?utm_source=slack" do
        params[:utm_source] = "slack"

        is_expected.to have_http_status(:ok)
      end

      specify "?level=entry&utm_source=slack" do
        params.merge!(level: "entry", utm_source: "slack")

        is_expected.to have_http_status(:ok)
      end

      specify "?level=entry&geo=sf-bay" do
        params.merge!(level: "entry", geo: "sf-bay")

        is_expected.to have_http_status(:forbidden)
      end

      context "with the Markdown twin" do
        let(:path) { "/jobs.md" }

        specify "?geo=sf-bay" do
          params[:geo] = "sf-bay"

          is_expected.to have_http_status(:forbidden)
        end
      end
    end

    context "with the crawler of Facebook link previews" do
      let(:request) { get "/jobs", params:, headers: {"User-Agent" => "facebookexternalhit/1.1 (+http://www.facebook.com/externalhit_uatext.php)"} }

      specify "?geo=sf-bay" do
        params[:geo] = "sf-bay"

        is_expected.to have_http_status(:ok)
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
