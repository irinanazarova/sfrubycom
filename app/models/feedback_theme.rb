class FeedbackTheme < ApplicationRecord
  include Revisable

  STATUSES = %w[reported planned shipped declined].freeze

  has_many :feedbacks, foreign_key: :theme_id, inverse_of: :theme, dependent: :nullify

  enum :status, STATUSES.index_with(&:itself), default: "reported", validate: true

  normalizes :title, with: -> { it.squish }

  validates :title, presence: true, uniqueness: {case_sensitive: false}

  scope :unresolved, -> { where(status: %w[reported planned]) }

  def self.most_voices_first
    left_joins(feedbacks: :user).group(:id)
      .select(arel_table[Arel.star], "COUNT(DISTINCT CASE WHEN users.admin THEN NULL ELSE COALESCE(feedbacks.user_id, -feedbacks.id) END) AS voices_count")
      .order(voices_count: :desc, id: :asc)
  end
end
