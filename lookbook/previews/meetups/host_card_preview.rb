module Meetups
  class HostCardPreview < ApplicationViewComponentPreview
    self.default_preview_template = "meetups/host_card_preview/default"

    # @!group States
    def full_profile = render_with(company: build_host(
      profile: {founders: "David Cramer and Chris Jennings", leadership: "Milin Desai, CEO",
                product: "Error tracking and performance monitoring for every major language.",
                history: "Started in 2008 as a Django plugin, open source from day one.",
                ruby_ecosystem: "sentry-ruby reports errors from Rails, Sidekiq and Resque.",
                ruby_source_url: "https://docs.sentry.io/platforms/ruby/", ruby_source_label: "Sentry for Ruby"},
      open_source: [["sentry-ruby", "The Ruby SDK"], ["sentry-rails", "Rails integration"]]
    ))

    def built_with_rails
      profile = {tag: "Built with Rails", summary: "Payroll, benefits and HR for small businesses.",
                 ruby_connection: "One of the largest Rails monoliths in the world."}
      render_with(company: build_host(name: "Gusto", profile:))
    end

    def hiring = render_with(company: build_host(name: "Gusto", profile: {tag: "Built with Rails"},
      open_roles: ["Staff Software Engineer, Payroll Platform"]))

    def other_tag = render_with(company: build_host(name: "Y Combinator", profile: {tag: "Accelerator", ruby_connection: nil}))
    # @!endgroup
  end
end
