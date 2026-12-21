class ScheduleBlock::Slot < ApplicationRecord
  self.table_name = "schedule_block_slots"

  include Revisable

  belongs_to :schedule_block
  belongs_to :talk, inverse_of: :schedule_slot

  delegate :conference, to: :schedule_block

  validates :talk, uniqueness: true
  validates :starts_at, presence: true
  validates :position, numericality: {only_integer: true, greater_than_or_equal_to: 0}

  def local_starts_at = starts_at.in_time_zone(conference.time_zone)
end
