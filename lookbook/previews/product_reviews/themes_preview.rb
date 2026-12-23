module ProductReviews
  class ThemesPreview < ApplicationViewComponentPreview
    # @!group States
    def none = render_with(themes: [])

    def some
      theme = FeedbackTheme.new(id: 1, title: "Show the salary on each job", status: "planned")
      theme.define_singleton_method(:voices_count) { 7 }
      render_with(themes: [theme])
    end
    # @!endgroup
  end
end
