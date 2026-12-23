class ProductReviewMailer < ApplicationMailer
  THEMES_SHOWN = 5

  def weekly
    @review = ProductReview.new
    @themes = FeedbackTheme.most_voices_first.where(status: %w[reported planned]).first(THEMES_SHOWN)
    @unread_count = Feedback.unread.count
    mail(to: user.email, subject: t(".subject"))
  end
end
