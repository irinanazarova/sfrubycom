module SponsorPackages
  class WidePackagePreview < ApplicationViewComponentPreview
    self.default_preview_template = "sponsor_packages/wide_package_preview/default"

    # @!group States
    def hosting = render_with(package: build_sponsor_package(name: "Host a community event", price_usd: nil, price_label: "With Ruby or Pickaxe",
      summary: "Make one of the community events yours. You cover the space, food and drinks. We bring the program and the people.",
      benefits: ["A hackathon, a Rails Girls workshop or the afterparty", "At your office or a venue we choose together", "The only sponsor brand at the event"]))
    # @!endgroup
  end
end
