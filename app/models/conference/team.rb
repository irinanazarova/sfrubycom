class Conference::Team < ApplicationRecord
  MIN_ATTENDEES = 2

  include Revisable

  belongs_to :conference
  belongs_to :company
  has_many :cloud_cards, -> { order(:position) }, dependent: :destroy, inverse_of: :team

  validates :company, uniqueness: {scope: :conference_id}
  validates :attendees_count, numericality: {only_integer: true, greater_than_or_equal_to: MIN_ATTENDEES}
end
