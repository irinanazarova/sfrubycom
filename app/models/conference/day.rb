class Conference::Day < ApplicationRecord
  self.table_name = "conference_days"

  include Revisable

  belongs_to :conference

  validates :date, presence: true, uniqueness: {scope: :conference_id}
  validates :date, inclusion: {in: ->(day) { day.conference.starts_on..day.conference.ends_on }, message: :outside_conference}, allow_nil: true, if: :conference

  def number = (date - conference.starts_on).to_i + 1
end
