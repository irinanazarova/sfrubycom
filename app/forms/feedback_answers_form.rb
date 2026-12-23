class FeedbackAnswersForm < ApplicationForm
  attribute :user
  attribute :answers, default: -> { {} }

  validate :something_answered

  def questions = Feedback::QUESTIONS.fetch(user.audience)

  private

  def submit!
    given_answers.each { |question, message| user.feedbacks.create!(kind: "answer", question:, message:) }
  end

  def given_answers = answers.slice(*questions).compact_blank

  def something_answered
    errors.add(:base, :nothing_answered) if given_answers.empty?
  end
end
