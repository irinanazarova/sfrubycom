class JobMark < ApplicationRecord
  KINDS = %w[saved applied].freeze

  belongs_to :user
  belongs_to :job

  enum :kind, KINDS.index_with(&:itself), validate: true

  scope :newest_first, -> { order(created_at: :desc, id: :desc) }
end
