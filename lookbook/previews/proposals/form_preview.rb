module Proposals
  class FormPreview < ApplicationViewComponentPreview
    # @!group States
    def for_a_guest = render_with(proposal: Proposal.new(duration_minutes: 10), open_meetups: [build_event], note: "You sign in on the next page, with GitHub or your email. What you wrote waits for you.")

    def with_errors = render_with(proposal: Proposal.new(user: build_user, links: ["https://ada"]).tap(&:validate), open_meetups: [build_event])
    # @!endgroup
  end
end
