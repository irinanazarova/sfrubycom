module Home
  class AllYearPreview < ApplicationViewComponentPreview
    self.default_preview_template = "home/all_year_preview/default"

    # @!group States
    def with_a_post = render_with(post: build_post)

    def without_a_post = render_with(post: nil)
    # @!endgroup
  end
end
