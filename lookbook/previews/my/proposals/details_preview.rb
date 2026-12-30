module My
  module Proposals
    class DetailsPreview < ApplicationViewComponentPreview
      # @!group States
      def sent = render_with(proposal: build_proposal)

      def withdrawn = render_with(proposal: build_proposal(withdrawn_at: Time.current))
      # @!endgroup
    end
  end
end
