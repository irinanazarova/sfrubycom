class Revision < ApplicationRecord
  ACTIONS = %w[create update].freeze

  belongs_to :record, polymorphic: true
  belongs_to :api_token

  validates :action, inclusion: {in: ACTIONS}

  delegate :name, to: :api_token, prefix: true

  scope :newest_first, -> { order(created_at: :desc, id: :desc) }
end
