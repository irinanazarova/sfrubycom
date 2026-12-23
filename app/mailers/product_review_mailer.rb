class ProductReviewMailer < ApplicationMailer
  THEMES_SHOWN = 5

  helper :product_reviews

  def weekly
    @review = ProductReview.new
    @themes = FeedbackTheme.unresolved.most_voices_first.first(THEMES_SHOWN)
    @unread_count = Feedback.unread.count
    mail(to: user.email, subject: t(".subject"))
  end
end
