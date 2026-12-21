class TicketTier < ApplicationRecord
  include Revisable

  belongs_to :conference

  validates :name, presence: true, uniqueness: {scope: :conference_id}
  validates :price_usd, numericality: {only_integer: true, greater_than: 0}

  scope :on_sale, ->(today = Date.current) { where(on_sale: true).where(ends_on: [nil, today..]) }
end
