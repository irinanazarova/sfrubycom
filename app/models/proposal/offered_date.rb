class Proposal::OfferedDate < ApplicationRecord
  self.table_name = "proposal_offered_dates"

  belongs_to :proposal, inverse_of: :offered_dates
  belongs_to :event

  validates :event, uniqueness: {scope: :proposal_id}
  validate :meetup_ahead, on: :create

  private

  def meetup_ahead
    errors.add(:event, :not_open) if event && !(event.meetup? && event.starts_at.future?)
  end
end
