require "rails_helper"

describe "/sponsors-2025" do
  describe "GET /" do
    let(:request) { get "/sponsors-2025" }

    it "is not found before the 2025 conference exists" do
      is_expected.to have_http_status(:not_found)
    end

    context "with the 2025 conference" do
      let_it_be(:conference) { create(:conference, year: 2025) }

      before_all do
        create(:sponsor_package, conference:, slots: 5, slots_claimed: 1, payment_url: "https://buy.stripe.com/emerald")
        create(:sponsor_package, conference:, slots: 1, slots_claimed: 1)
        create(:sponsor_package, conference:, price_usd: nil, on_sale: false)
        create(:sponsorship, sponsor_tier: create(:sponsor_tier, conference:), company: create(:company, :with_logo))
        create(:sponsorship, sponsor_tier: create(:sponsor_tier, conference:), company: create(:company, url: nil))
      end

      it { is_expected.to have_http_status(:ok) }
    end

    context "N+1", :n_plus_one do
      let_it_be(:conference) { create(:conference, year: 2025) }

      populate do |n|
        create_list(:sponsor_package, n, conference:)
        create_list(:sponsor_tier, n, conference:).each do |sponsor_tier|
          create(:sponsorship, sponsor_tier:, company: create(:company, :with_logo))
          create(:sponsorship, sponsor_tier:)
        end
      end

      specify do
        expect { get "/sponsors-2025" }.to perform_constant_number_of_queries
      end
    end
  end
end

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
        create_list(:sponsor_package, n, conference:, payment_url: "https://buy.stripe.com/ruby")
        create_list(:sponsor_tier, n, conference:).each do |sponsor_tier|
          create(:sponsorship, sponsor_tier:, company: create(:company, :with_logo))
          create(:sponsorship, sponsor_tier:)
        end
        create_list(:conference_team, n, conference:, attendees_count: 3).each { create(:cloud_card, :with_sprite, team: it) }
      end

      specify do
        expect { get "/sponsor-2026" }.to perform_constant_number_of_queries
      end

      specify "/sponsor-2026.md" do
        expect { get "/sponsor-2026.md" }.to perform_constant_number_of_queries
      end
    end
  end
end

describe "/sponsor-2027" do
  describe "GET /" do
    let(:request) { get "/sponsor-2027" }

    it "is not found before the 2027 conference exists" do
      is_expected.to have_http_status(:not_found)
    end

    context "with the 2027 conference" do
      let_it_be(:conference) { create(:conference, year: 2027, starts_on: Date.new(2027, 9, 9), ends_on: Date.new(2027, 9, 9)) }

      before_all do
        create(:sponsor_package, conference:, badge: "Year-round hiring", featured: true)
        create(:sponsor_package, conference:, price_usd: nil, price_label: "With Ruby or Pickaxe", contact_label: "Ask about hosting")
      end

      it { is_expected.to have_http_status(:ok) }

      it "shows the sponsors of 2026, the teams in the 2026 room and the count of 2025" do
        conference_2026 = create(:conference, year: 2026)
        create(:sponsorship, sponsor_tier: create(:sponsor_tier, conference: conference_2026), company: create(:company, :with_logo, slug: "figma"))
        create(:cloud_card, :with_sprite, team: create(:conference_team, conference: conference_2026, attendees_count: 3))
        create(:sponsorship, sponsor_tier: create(:sponsor_tier, conference: create(:conference, year: 2025)))

        is_expected.to have_http_status(:ok)
      end
    end

    context "N+1", :n_plus_one do
      let_it_be(:conference) { create(:conference, year: 2027) }
      let_it_be(:previous_conference) { create(:conference, year: 2026) }

      populate do |n|
        create_list(:sponsor_package, n, conference:, payment_url: "https://buy.stripe.com/ruby")
        create_list(:sponsor_tier, n, conference: previous_conference).each do |sponsor_tier|
          create(:sponsorship, sponsor_tier:, company: create(:company, :with_logo))
          create(:sponsorship, sponsor_tier:)
        end
        create_list(:conference_team, n, conference: previous_conference, attendees_count: 3).each { create(:cloud_card, :with_sprite, team: it) }
      end

      specify do
        expect { get "/sponsor-2027" }.to perform_constant_number_of_queries
      end

      specify "/sponsor-2027.md" do
        expect { get "/sponsor-2027.md" }.to perform_constant_number_of_queries
      end
    end
  end
end

describe "/sponsor-2026.md" do
  describe "GET /" do
    let(:request) { get "/sponsor-2026.md" }

    before { create(:sponsor_package, conference:, payment_url: "https://buy.stripe.com/ruby") }

    context "when the conference is over" do
      let(:conference) { create(:conference, year: 2026, starts_on: 1.month.ago.to_date) }

      it "gives agents no payment link" do
        request

        expect(response.body).not_to include("buy.stripe.com")
      end

      it "lists each package once, and gives no reasons to sponsor and no contact" do
        request

        expect(response.body.scan(/^### /).size).to eq(1)
        expect(response.body).not_to include("Why sponsor")
        expect(response.body).not_to include(CommunityConfig.sponsorship_email)
      end
    end

    context "when the conference is ahead" do
      let(:conference) { create(:conference, year: 2026, starts_on: 1.month.from_now.to_date) }

      it "gives agents the payment link" do
        request

        expect(response.body).to include("https://buy.stripe.com/ruby")
      end
    end
  end
end

describe "/sponsors" do
  describe "GET /" do
    let(:request) { get "/sponsors" }

    it { is_expected.to redirect_to("/sponsor-2027") }
  end
end
