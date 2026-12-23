module SponsorPackages
  class PackagePreview < ApplicationViewComponentPreview
    self.default_preview_template = "sponsor_packages/package_preview/default"

    # @!group States
    def featured_with_payment_link = render_with(package: build_sponsor_package(name: "Pickaxe tier", emoji: "⛏️", price_usd: 20_000,
      summary: "Maximum visibility", badge: "Most visibility", featured: true, payment_url: "https://buy.stripe.com/pickaxe"))

    def with_payment_link = render_with(package: build_sponsor_package(name: "Emerald", price_usd: 4_000, payment_url: "https://buy.stripe.com/emerald"))

    def without_price = render_with(package: build_sponsor_package(name: "Afterparty", price_usd: nil, summary: "Exclusive branding",
      benefits: ["Up to 10 conference tickets", "Exclusive branding at the afterparty"]))

    def with_contact_label = render_with(package: build_sponsor_package(name: "Emerald tier", price_usd: 4_000), contact_label: "Ask about Emerald")

    def of_a_past_conference = render_with(package: build_sponsor_package(name: "Emerald tier", price_usd: 4_000,
      payment_url: "https://buy.stripe.com/emerald", conference: build_conference_2026), contact_id: nil)

    def with_price_label = render_with(package: build_sponsor_package(name: "Host a community event", price_usd: nil, price_label: "With Ruby or Pickaxe"))

    def pixel_look = render_with(package: build_sponsor_package(name: "Pickaxe", price_usd: 20_000, badge: "Year-round hiring", featured: true),
      contact_label: "Ask about Pickaxe", look: "pixel")
    # @!endgroup
  end
end
