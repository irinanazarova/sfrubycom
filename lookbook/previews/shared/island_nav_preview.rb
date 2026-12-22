module Shared
  class IslandNavPreview < ApplicationViewComponentPreview
    self.default_preview_template = "shared/island_nav_preview/default"

    # @!group States
    def external_links = render_with(title: "More ways to reach us", items: [
      {href: "https://slack.example.com", label: "Join Slack", icon: :heart, external: true},
      {href: "https://x.com/sfrubyconf", label: "On X", icon: :quest, external: true},
      {href: "https://sfruby.substack.com", label: "Newsletter", icon: :envelope, external: true}
    ])

    def every_sprite = render_with(title: "Choose your quest", items: [
      {href: "/sponsor-2027", label: "Sponsor", icon: :coin},
      {href: "/contact", label: "Contact us", icon: :envelope},
      {href: "/2026", label: "The conference", icon: :ticket},
      {href: "/jobs", label: "Ruby jobs", icon: :briefcase}
    ])
    # @!endgroup
  end
end
