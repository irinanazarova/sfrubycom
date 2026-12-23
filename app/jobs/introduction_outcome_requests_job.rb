class IntroductionOutcomeRequestsJob < ApplicationJob
  queue_as :default

  def perform
    Introduction.outcome_request_due.find_each do |introduction|
      Rails.error.handle { IntroductionMailer.with(introduction:).outcome_request.deliver_later if introduction.record_outcome_request }
    end
  end
end
