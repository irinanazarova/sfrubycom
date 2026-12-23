class Revision < ApplicationRecord
  ACTIONS = %w[create update].freeze

  belongs_to :record, polymorphic: true
  belongs_to :api_token, optional: true
  belongs_to :user, optional: true

  validates :action, inclusion: {in: ACTIONS}
  validates :author_name, presence: true

  scope :newest_first, -> { order(created_at: :desc, id: :desc) }
end
