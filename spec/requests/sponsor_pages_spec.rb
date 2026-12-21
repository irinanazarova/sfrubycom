require "rails_helper"

describe "/sponsor-2026" do
  describe "GET /" do
    let(:request) { get "/sponsor-2026" }

    it "is not found before the 2026 conference exists" do
      is_expected.to have_http_status(:not_found)
    end

    context "with the 2026 conference" do
      let_it_be(:conference) { create(:conference, year: 2026) }

      before_all do
        create(:sponsor_package, conference:, payment_url: "https://buy.stripe.com/pickaxe", featured: true, badge: "Most visibility")
        create(:sponsor_package, conference:, price_usd: nil)
        create(:sponsorship, sponsor_tier: create(:sponsor_tier, conference:, logo_size: "xl", shares_row: true), company: create(:company, :with_logo, logo_shape: "wide"))
        create(:sponsorship, sponsor_tier: create(:sponsor_tier, conference: create(:conference, year: 2025)))
      end

      it { is_expected.to have_http_status(:ok) }
    end

    context "N+1", :n_plus_one do
      let_it_be(:conference) { create(:conference, year: 2026) }

      populate do |n|
        create_list(:sponsor_package, n, conference:)
        create_list(:sponsor_tier, n, conference:).each do |sponsor_tier|
          create(:sponsorship, sponsor_tier:, company: create(:company, :with_logo))
          create(:sponsorship, sponsor_tier:)
        end
      end

      specify do
        expect { get "/sponsor-2026" }.to perform_constant_number_of_queries
      end
    end
  end
end
