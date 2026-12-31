module Proposals
  class StagePreview < ApplicationViewComponentPreview
    # @!group States
    def blank = render_with(proposal: Proposal.new(duration_minutes: 10))

    def filled = render_with(proposal: build_proposal)

    def long_title = render_with(proposal: build_proposal(title: "How we moved four thousand specs, eleven services and one very old monolith to a single machine without anyone noticing"))
    # @!endgroup
  end
end
