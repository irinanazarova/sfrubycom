module Startups
  class CardPreview < ApplicationViewComponentPreview
    self.default_preview_template = "startups/card_preview/default"

    # @!group States
    def unicorn_with_demo = render_with(company: build_startup(name: "NexHealth", founded_year: 2017, funding: "$177M total",
      funding_url: "https://example.com/funding", valuation_usd: 1_000_000_000, demo_youtube_id: "lsYyTPKoHEM",
      news: "Healthtech unicorn with a universal API for practices", news_url: "https://example.com/news"))

    def yc_seed = render_with(company: build_startup(name: "Finta", yc: true, founded_year: 2022, funding: "$2M seed"))

    def hiring = render_with(company: build_startup(name: "Bolt.new", funding: "$105M Series B",
      open_roles: ["Senior Rails Engineer", "Software Engineer, New Grad"]))

    def bootstrapped = render_with(company: build_startup(name: "Recognize", funding: "Bootstrapped"))

    def description_only = render_with(company: build_startup(name: "Koah Labs"))
    # @!endgroup
  end
end
