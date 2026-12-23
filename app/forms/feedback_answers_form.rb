class FeedbackAnswersForm < ApplicationForm
  attribute :user
  attribute :answers, default: -> { {} }

  validate :something_answered, :answers_acceptable

  def questions = Feedback::QUESTIONS.fetch(user.audience)

  private

  def submit! = feedbacks.each(&:save!)

  def feedbacks
    @feedbacks ||= answers.slice(*questions).compact_blank.map { |question, message| Feedback.new(user:, kind: "answer", question:, message:) }
  end

  def something_answered
    errors.add(:base, :nothing_answered) if feedbacks.empty?
  end

  def answers_acceptable
    feedbacks.reject(&:valid?).each { errors.merge!(it.errors) }
  end
end
