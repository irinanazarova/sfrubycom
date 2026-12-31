require "rails_helper"

describe "/about" do
  describe "GET /" do
    let(:request) { get "/about" }

    it { is_expected.to have_http_status(:ok) }

    context "with startups, videos and jobs" do
      before do
        create(:company, :with_demo_video, ruby_product: true)
        create(:job)
      end

      it { is_expected.to have_http_status(:ok) }

      specify ".md" do
        get "/about.md"

        expect(response).to have_http_status(:ok)
        expect(response.media_type).to eq("text/markdown")
      end
    end
  end
end

describe "/ruby-vs-python" do
  describe "GET /" do
    let(:request) { get "/ruby-vs-python" }

    it { is_expected.to have_http_status(:ok) }

    specify ".md" do
      get "/ruby-vs-python.md"

      expect(response).to have_http_status(:ok)
      expect(response.media_type).to eq("text/markdown")
      expect(response.body).to include(BenchmarkReport.ruby_vs_python.frameworks.fastapi.rps.to_fs(:delimited), "> On development builds, Ruby 4.1 with ZJIT beats CPython 3.16")
    end
  end
end

describe "/why-ruby" do
  describe "GET /" do
    let(:request) { get "/why-ruby" }

    it { is_expected.to have_http_status(:ok) }

    specify ".md" do
      get "/why-ruby.md"

      expect(response).to have_http_status(:ok)
      expect(response.media_type).to eq("text/markdown")
      expect(response.body).to include("4x faster", "(#{RubyTools.url("Are We Fast Yet")})")
    end
  end
end

describe "/contact" do
  describe "GET /" do
    let(:request) { get "/contact" }

    it { is_expected.to have_http_status(:ok) }
  end
end

describe "/host" do
  describe "GET /" do
    let(:request) { get "/host" }

    it { is_expected.to have_http_status(:ok) }

    context "with hosts with and without a logo" do
      before do
        create(:company, :host, :with_logo)
        create(:company, :host, url: nil)
      end

      it { is_expected.to have_http_status(:ok) }
    end

    context "N+1", :n_plus_one do
      populate do |n|
        create_list(:company, n, :host, :with_logo)
      end

      specify do
        expect { get "/host" }.to perform_constant_number_of_queries
      end
    end
  end
end

describe "/scholarship" do
  describe "GET /" do
    let(:request) { get "/scholarship" }

    it { is_expected.to have_http_status(:ok) }

    it "is there before the deadline too" do
      travel_to Time.zone.local(2026, 10, 1)

      is_expected.to have_http_status(:ok)
    end

    describe ".md" do
      let(:request) { get "/scholarship.md" }

      it "gives agents the application form until the deadline" do
        travel_to Time.zone.local(2026, 10, 1)

        is_expected.to have_http_status(:ok)
        expect(response.media_type).to eq("text/markdown")
        expect(response.body).to include(CommunityConfig.scholarship_application_url)
      end

      it "says that applications are closed after the deadline" do
        travel_to Time.zone.local(2026, 11, 1)

        is_expected.to have_http_status(:ok)
        expect(response.body).to include("Applications closed on")
        expect(response.body).not_to include(CommunityConfig.scholarship_application_url)
        expect(response.body).not_to match(/we review applications|you can apply from anywhere, as long as you can be in san francisco on/i)
      end
    end
  end
end

describe "/cc" do
  describe "GET /" do
    let(:request) { get "/cc" }

    it { is_expected.to have_http_status(:ok) }
  end
end
