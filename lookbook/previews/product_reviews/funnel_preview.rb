module ProductReviews
  class FunnelPreview < ApplicationViewComponentPreview
    def default
      rows = [["joined", [4, 12, 0]], ["visited", [9, 15, 2]], ["clicked_apply", [3, 0, 1]]].map { |metric, people_counts| ProductReview::Row.new(metric:, people_counts:) }
      render_with(weeks: [Date.new(2026, 12, 21), Date.new(2026, 12, 14), Date.new(2026, 12, 7)], rows:)
    end
  end
end
