class ProductReviewEmailJob < ApplicationJob
  queue_as :default

  def perform
    User.admins.find_each { |user| ProductReviewMailer.with(user:).weekly.deliver_later }
  end
end
