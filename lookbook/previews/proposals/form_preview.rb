module Proposals
  class FormPreview < ApplicationViewComponentPreview
    # @!group States
    def for_a_guest = render_with(proposal: Proposal.new(duration_minutes: 10), open_meetups: [build_event], note: "Next, sign in with GitHub or your email. We keep what you wrote, and you send it after that.")

    def with_errors = render_with(proposal: Proposal.new(user: build_user, links: ["https://ada"]).tap(&:validate), open_meetups: [build_event])
    # @!endgroup
  end
end
