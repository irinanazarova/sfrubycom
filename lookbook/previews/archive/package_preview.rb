module Archive
  class PackagePreview < ApplicationViewComponentPreview
    layout "lookbook/archive_preview"
    self.default_preview_template = "archive/package_preview/default"

    # @!group States
    def of_the_2026_conference = render_with(package: build_sponsor_package(name: "Emerald tier", price_usd: 4_000,
      payment_url: "https://buy.stripe.com/emerald", conference: build_conference_2026))

    def featured = render_with(package: build_sponsor_package(name: "Pickaxe tier", emoji: "⛏️", price_usd: 20_000,
      summary: "Maximum visibility", badge: "Most visibility", featured: true, conference: build_conference_2026))

    def without_price = render_with(package: build_sponsor_package(name: "Afterparty", price_usd: nil, summary: "Exclusive branding",
      benefits: ["Up to 10 conference tickets", "Exclusive branding at the afterparty"], conference: build_conference_2026))
    # @!endgroup
  end
end
