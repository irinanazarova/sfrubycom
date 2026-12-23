class FeedbackMailer < ApplicationMailer
  def request_answers
    mail(to: user.email, reply_to: CommunityConfig.contact_email, subject: t(".subject"))
  end
end
