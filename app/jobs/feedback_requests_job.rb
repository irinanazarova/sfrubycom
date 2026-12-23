class FeedbackRequestsJob < ApplicationJob
  queue_as :default

  def perform
    User.feedback_request_due.find_each do |user|
      Rails.error.handle { FeedbackMailer.with(user:).request_answers.deliver_later if user.record_feedback_request }
    end
  end
end
