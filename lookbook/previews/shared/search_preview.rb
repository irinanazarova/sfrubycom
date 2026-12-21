module Shared
  class SearchPreview < ApplicationViewComponentPreview
    self.default_preview_template = "shared/search_preview/default"

    # @!group States
    def empty = render_with(query: "")

    def with_query = render_with(query: "hotwire")
    # @!endgroup
  end
end
