class PostEmailJob < ApplicationJob
  include ActiveJob::Continuable

  PRIORITY_AFTER_SIGN_IN_LINKS = 10

  queue_as :default

  discard_on ActiveJob::DeserializationError::RecordNotFound

  def perform(post)
    step(:record_email) { return unless post.record_email }

    step :enqueue_emails do |step|
      BlogSubscription.find_in_batches(start: step.cursor) do |subscriptions|
        ActionMailer.deliver_all_later(subscriptions.map { PostMailer.with(post:, subscription: it).published }, priority: PRIORITY_AFTER_SIGN_IN_LINKS)
        step.advance! from: subscriptions.last.id
      end
    end
  end
end
