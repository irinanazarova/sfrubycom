class PostEmailJob < ApplicationJob
  queue_as :default

  def perform(post)
    BlogSubscription.find_in_batches do |subscriptions|
      ActionMailer.deliver_all_later(subscriptions.map { PostMailer.with(post:, subscription: it).published })
    end
  end
end
