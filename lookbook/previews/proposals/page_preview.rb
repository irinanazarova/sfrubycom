module Proposals
  class PagePreview < ApplicationViewComponentPreview
    layout "lookbook/page_preview"

    def default = render_with(proposal: build_proposal, open_meetups: [build_event])
  end
end
