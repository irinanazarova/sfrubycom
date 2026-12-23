class ProductReviewsController < AdminController
  def show
    @review = ProductReview.new
    @themes = FeedbackTheme.most_voices_first
    @unread_feedback = Feedback.unread.newest_first.includes(:user, :theme)
  end
end
