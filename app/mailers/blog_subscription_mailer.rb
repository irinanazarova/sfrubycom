class BlogSubscriptionMailer < ApplicationMailer
  def confirmation
    @token = BlogSubscription::ConfirmationToken.generate(params.fetch(:email))
    mail(to: params.fetch(:email), subject: t(".subject"))
  end
end
