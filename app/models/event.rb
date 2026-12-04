class Event < ApplicationRecord
  KINDS = %w[meetup workshop hackathon social community].freeze

  belongs_to :host_company, class_name: "Company", optional: true, inverse_of: :hosted_events
  belongs_to :conference, optional: true
  has_many :talks, dependent: :restrict_with_error

  HOSTED_KINDS = %w[meetup workshop].freeze

  enum :kind, KINDS.index_with(&:itself), validate: true

  scope :hosted, -> { where(kind: HOSTED_KINDS) }

  validates :luma_id, :luma_url, :name, :starts_at, :ends_at, :time_zone, presence: true
  validates :luma_id, :luma_url, uniqueness: true
  validates :time_zone, inclusion: {in: TZInfo::Timezone.all_identifiers}
  validates :ends_at, comparison: {greater_than_or_equal_to: :starts_at}, if: -> { starts_at && ends_at }

  def local_starts_at = starts_at.in_time_zone(time_zone)

  def local_date = local_starts_at.to_date
end
