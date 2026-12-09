require "system_helper"

describe "Sponsor 2026" do
  before do
    conference = create(:conference, year: 2026)
    create(:sponsor_package, conference:, name: "Pickaxe tier", payment_url: "https://buy.stripe.com/pickaxe")
    create(:sponsor_package, conference:, name: "Afterparty", price_usd: nil)
    create(:sponsorship, sponsor_tier: create(:sponsor_tier, conference:, name: "Ruby Sponsors"), company: create(:company, name: "Typesense"))
  end

  it "shows the packages and the sponsors, and opens the sponsorship email from a package" do
    visit "/sponsor-2026"

    expect(page).to have_css("article", count: 2)
    expect(page).to have_link("Pay (Stripe)", count: 1)
    expect(page).to have_css("section[aria-label='Ruby Sponsors']", text: "Typesense")

    within("article", text: "Afterparty") { click_on "Contact" }

    within("dialog[open]") do
      expect(page).to have_text(CommunityConfig.sponsorship_email)
      expect(page).to have_no_text("Subject:")
      expect(page).to have_link("Open in email app", href: "mailto:#{CommunityConfig.sponsorship_email}?subject=SF%20Ruby%202026%20Sponsorship")
    end
  end
end
