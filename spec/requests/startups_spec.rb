require "rails_helper"

describe "/startups" do
  describe "GET /" do
    let(:request) { get "/startups" }

    before { create(:company, :startup) }

    it { is_expected.to have_http_status(:ok) }

    context "N+1", :n_plus_one do
      populate do |n|
        create_list(:company, n, :startup, :with_logo, :with_demo_video).each { create(:job, company: it) }
      end

      specify do
        expect { get "/startups" }.to perform_constant_number_of_queries
      end

      specify "/startups.md" do
        expect { get "/startups.md" }.to perform_constant_number_of_queries
      end
    end
  end
end
