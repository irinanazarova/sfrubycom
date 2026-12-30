class PostMailer < ApplicationMailer
  def published
    @post = params.fetch(:post)
    return unless @post.published?

    subscription = params.fetch(:subscription)
    @unsubscription_url = blog_subscription_unsubscription_url(BlogSubscription::UnsubscriptionToken.generate(subscription.email))

    allow_one_click_unsubscribe(@unsubscription_url)
    mail(to: subscription.email, reply_to: CommunityConfig.contact_email, subject: @post.title)
  end
end
