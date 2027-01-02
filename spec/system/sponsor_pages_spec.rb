require "system_helper"

describe "Sponsor 2026" do
  before do
    conference = create(:conference, year: 2026, starts_on: 1.month.ago.to_date)
    create(:sponsor_package, conference:, name: "Pickaxe tier", payment_url: "https://buy.stripe.com/pickaxe")
    create(:sponsor_package, conference:, name: "Afterparty", price_usd: nil)
    create(:sponsorship, sponsor_tier: create(:sponsor_tier, conference:, name: "Ruby Sponsors"), company: create(:company, name: "Typesense"))
  end

  it "keeps the packages and the sponsors, takes no payment, and leads to the 2027 packages" do
    visit "/sponsor-2026"

    expect(page).to have_css("html[data-design-system='archive']")
    expect(page).to have_css("article", count: 2)
    expect(page).to have_css("section[aria-label='Ruby Sponsors']", text: "Typesense")
    expect(page).to have_no_link(href: /stripe/)
    expect(page).to have_no_link(href: /mailto:/, visible: :all)
    expect(page).to have_no_button("Contact")
    expect(page).to have_no_button("Get in touch")
    expect(page).to have_link("See 2027 packages", href: "/sponsor-2027#tiers")
  end
end

describe "Sponsor 2027" do
  before do
    conference = create(:conference, year: 2027, starts_on: 1.year.from_now.to_date)
    create(:sponsor_package, conference:, name: "Pickaxe", price_usd: 20_000, badge: "Year-round hiring", featured: true)
    create(:sponsor_package, conference:, name: "Host a community event", price_usd: nil, price_label: "With Ruby or Pickaxe", contact_label: "Ask about hosting")
  end

  it "asks about a package with an email that names the package and its price" do
    visit "/sponsor-2027"

    expect(page).to have_css("html[data-design-system='field-guide']")
    expect(page).to have_link("See packages from $20,000", href: "#tiers")
    within("article", text: "$20,000") { click_on "Ask about Pickaxe" }

    within("dialog[open]") do
      expect(page).to have_text("Pickaxe: $20,000 USD. Email #{CommunityConfig.sponsorship_contact_name} to discuss availability and terms.")
      expect(page).to have_link("Open in email app", href: /\Amailto:#{Regexp.escape(CommunityConfig.sponsorship_email)}\?body=Hi%20#{CommunityConfig.sponsorship_contact_name}.*Pickaxe%20%28%2420%2C000%29.*&subject=SF%20Ruby%202027%3A%20Pickaxe/)
    end
  end

  it "offers a bank transfer next to the payment link of a big package only" do
    conference = Conference.find_by!(year: 2027)
    create(:sponsor_package, conference:, name: "Ruby", price_usd: 10_000, payment_url: "https://buy.stripe.com/ruby")
    create(:sponsor_package, conference:, name: "Emerald", price_usd: 4_000, payment_url: "https://buy.stripe.com/emerald")

    visit "/sponsor-2027"

    within("article", text: "$10,000") { expect(page).to have_text("Pay by card or bank transfer") }
    within("article", text: "$4,000") do
      expect(page).to have_link("Pay (Stripe)")
      expect(page).to have_no_text("bank transfer")
    end
  end

  it "offers hosting a community event with the packages that include it" do
    visit "/sponsor-2027"

    within("article", text: "Host a community event") do
      expect(page).to have_text("With Ruby or Pickaxe")
      click_on "Ask about hosting"
    end

    within("dialog[open]") do
      expect(page).to have_text("Host a community event: With Ruby or Pickaxe. Email #{CommunityConfig.sponsorship_contact_name} to discuss availability and terms.")
      expect(page).to have_link("Open in email app", href: /subject=SF%20Ruby%202027%3A%20Host%20a%20community%20event%20%28With%20Ruby%20or%20Pickaxe%29/)
    end
  end

  it "shows the companies that sent teams in 2026 behind a disclosure, each person linked to their Cloud Card" do
    team = create(:conference_team, conference: create(:conference, year: 2026), company: create(:company, name: "Persona"), attendees_count: 3)
    create(:cloud_card, :with_sprite, team:, person_name: "Ada Lovelace", url: "https://clouds.sfruby.com/e/2026-bits/ada-lovelace")

    visit "/sponsor-2027"

    expect(page).to have_no_css("h3", text: /Persona/i)
    find("summary", text: "See the companies that sent teams in 2026").click

    expect(page).to have_css("h2", text: /Ruby companies in the room/i)
    expect(page).to have_css("h3", text: /Persona/i)
    expect(page).to have_css("a[aria-label=\"Ada Lovelace's Cloud Card\"][href='https://clouds.sfruby.com/e/2026-bits/ada-lovelace']")
  end
end

describe "Sponsors 2025" do
  before do
    conference = create(:conference, year: 2025, starts_on: 1.year.ago.to_date)
    create(:sponsor_package, conference:, name: "Emerald", slots: 18, slots_claimed: 14, payment_url: "https://buy.stripe.com/emerald")
    create(:sponsor_package, conference:, name: "Ruby", slots: 10, slots_claimed: 8, on_sale: false, benefits: ["Lightning talk opportunity"])
    create(:sponsor_package, conference:, name: "Travel", slots: 1, slots_claimed: 1)
    create(:sponsorship, sponsor_tier: create(:sponsor_tier, conference:, name: "Pickaxe"), company: create(:company, name: "Chime"))
  end

  it "shows the sponsors by tier, then what each closed package had left and its benefits" do
    visit "/sponsors-2025"

    expect(page).to have_css("h3", text: /Pickaxe/i)
    expect(page).to have_link("Chime")
    expect(page).to have_css("h2", text: "2025 packages (closed)")
    within("li", text: "Emerald") { expect(page).to have_text("14 of 18 claimed") }
    within("li", text: /Ruby.*8 of 10 claimed/m) { click_on "View benefits of Ruby" }

    within("dialog[open]") do
      expect(page).to have_css("h2", text: /Ruby Tier Benefits/i)
      expect(page).to have_text("Lightning talk opportunity")
    end

    within("li", text: "Travel") { expect(page).to have_text(/Sold out/i) }
    expect(page).to have_no_link(href: /stripe|mailto:/, visible: :all)
    expect(page).to have_no_button("Contact")
    expect(page).to have_link("See 2027 packages", href: "/sponsor-2027#tiers")
  end
end

describe "Sponsor pages across design systems" do
  before do
    create(:conference, year: 2026, starts_on: 1.month.ago.to_date)
    create(:sponsor_package, conference: create(:conference, year: 2027, starts_on: 1.year.from_now.to_date), name: "Pickaxe", price_usd: 20_000)
  end

  it "switches the design system when a click leads from the live site to the archive and back" do
    visit "/sponsor-2027"
    within("footer") { click_on "2026 sponsors" }

    expect(page).to have_css("html[data-design-system='archive']")

    click_on "See 2027 packages"

    expect(page).to have_css("html[data-design-system='field-guide']")

    page.go_back

    expect(page).to have_css("html[data-design-system='archive']")
  end
end
