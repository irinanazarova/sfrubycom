module Home
  class ConferencePreview < ApplicationViewComponentPreview
    self.default_preview_template = "home/conference_preview/default"

    # @!group States
    def early_bird = render_with(ticket_tier: TicketTier.new(name: "Early bird", price_usd: 250, ends_on: Date.new(2027, 2, 26)))

    def tier_without_a_deadline = render_with(ticket_tier: TicketTier.new(name: "Company-sponsored", price_usd: 650))

    def nothing_on_sale = render_with(ticket_tier: nil)
    # @!endgroup

    private

    def render_with(**locals) = super(conference: build_conference, **locals)
  end
end
