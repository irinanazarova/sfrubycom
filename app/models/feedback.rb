class Feedback < ApplicationRecord
  include Revisable

  KINDS = %w[problem idea praise answer].freeze
  QUESTIONS = {
    "engineer" => %w[first_use missing],
    "recruiter" => %w[candidate_quality missing]
  }.freeze
  MESSAGE_MAX_LENGTH = 5_000
  PAGE_MAX_LENGTH = 200

  belongs_to :user, optional: true
  belongs_to :theme, class_name: "FeedbackTheme", optional: true, inverse_of: :feedbacks

  enum :kind, KINDS.index_with(&:itself), validate: true
  enum :audience, User::AUDIENCES.index_with(&:itself), validate: true

  normalizes :message, with: -> { it.strip }
  normalizes :page, with: -> { it.first(PAGE_MAX_LENGTH).presence }

  before_validation(on: :create) { self.audience = user.audience if user }

  validates :message, presence: true, length: {maximum: MESSAGE_MAX_LENGTH}
  validates :question, inclusion: {in: ->(feedback) { QUESTIONS.fetch(feedback.audience, []) }}, if: :answer?
  validates :question, absence: true, unless: :answer?

  scope :unread, -> { where(read_at: nil) }
  scope :newest_first, -> { order(created_at: :desc, id: :desc) }

  def mark_read(at: Time.current) = read_at? || update(read_at: at)
end
