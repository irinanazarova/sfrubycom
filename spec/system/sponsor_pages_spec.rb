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

describe "Sponsor 2027" do
  before do
    conference = create(:conference, year: 2027)
    create(:sponsor_package, conference:, name: "Pickaxe tier", price_usd: 20_000)
    create(:sponsor_package, conference:, name: "Afterparty", price_usd: nil)
  end

  it "asks about a package with an email that names the package and its price" do
    visit "/sponsor-2027"

    within("article", text: "Afterparty") { expect(page).to have_text("Custom quote") }
    within("article", text: "Pickaxe tier") { click_on "Ask about Pickaxe" }

    within("dialog[open]") do
      expect(page).to have_text("Pickaxe tier: $20,000 USD. Email #{CommunityConfig.sponsorship_contact_name} to discuss availability and terms.")
      expect(page).to have_link("Open in email app", href: /\Amailto:#{Regexp.escape(CommunityConfig.sponsorship_email)}\?body=Hi%20#{CommunityConfig.sponsorship_contact_name}.*Pickaxe%20tier%20%28%2420%2C000%29.*&subject=SF%20Ruby%202027%3A%20Pickaxe%20tier/)
    end
  end
end

describe "Sponsors 2025" do
  before do
    conference = create(:conference, year: 2025)
    create(:sponsor_package, conference:, name: "Emerald", slots: 18, slots_claimed: 14, payment_url: "https://buy.stripe.com/emerald")
    create(:sponsor_package, conference:, name: "Ruby", slots: 10, slots_claimed: 8, on_sale: false, benefits: ["Lightning talk opportunity"])
    create(:sponsorship, sponsor_tier: create(:sponsor_tier, conference:, name: "Pickaxe"), company: create(:company, name: "Chime"))
  end

  it "shows what each package had left, its benefits and the confirmed sponsors" do
    visit "/sponsors-2025"

    within("tr", text: "Emerald") do
      expect(page).to have_text("Available")
      expect(page).to have_text("14/18 claimed")
      expect(page).to have_link("Send Payment", href: "https://buy.stripe.com/emerald")
    end
    within("tr", text: "Ruby") do
      expect(page).to have_text("Closed")
      expect(page).to have_text("Not Available")
      click_on "View benefits"
    end

    within("dialog[open]") do
      expect(page).to have_css("h2", text: /Ruby Tier Benefits/i)
      expect(page).to have_text("Lightning talk opportunity")
    end

    expect(page).to have_text("Pickaxe Sponsor")
  end
end
