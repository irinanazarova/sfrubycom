class CheckIn < ApplicationRecord
  include EmailMatchable

  validates :checked_in_at, presence: true

  def self.due_gatherings(now: Time.current)
    [Event, Conference].flat_map { it.check_ins_due(now).to_a }.sort_by { it.check_ins_attempted_at.to_i }
  end
end
