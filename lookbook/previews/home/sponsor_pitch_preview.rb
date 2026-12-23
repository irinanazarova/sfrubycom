module Home
  class SponsorPitchPreview < ApplicationViewComponentPreview
    self.default_preview_template = "home/sponsor_pitch_preview/default"

    # @!group States
    def with_a_price = render_with(lowest_sponsorship_usd: 4000)

    def without_a_price = render_with(lowest_sponsorship_usd: nil)
    # @!endgroup

    private

    def render_with(**locals) = super(conference: build_conference, **locals)
  end
end
