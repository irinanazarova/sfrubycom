class Event < ApplicationRecord
  include Attendable
  include Revisable

  KINDS = %w[meetup workshop hackathon social community].freeze
  HOSTED_KINDS = %w[meetup workshop].freeze

  belongs_to :host_company, class_name: "Company", optional: true, inverse_of: :hosted_events
  belongs_to :conference, optional: true
  has_many :talks, dependent: :restrict_with_error
  has_many :videos, dependent: :nullify
  has_many :photo_albums, dependent: :nullify
  has_many :proposal_offered_dates, class_name: "Proposal::OfferedDate", dependent: :delete_all

  enum :kind, KINDS.index_with(&:itself), validate: true

  validates :luma_id, :luma_url, :name, :starts_at, :ends_at, :time_zone, presence: true
  validates :luma_id, :luma_url, uniqueness: true
  validates :time_zone, inclusion: {in: TZInfo::Timezone.all_identifiers}
  validates :cover_url, format: {with: HTTPS_URL}, allow_blank: true
  validates :spots_remaining, numericality: {only_integer: true, greater_than_or_equal_to: 0}, allow_nil: true
  validates :ends_at, comparison: {greater_than_or_equal_to: :starts_at}, if: -> { starts_at && ends_at }

  scope :hosted, -> { where(kind: HOSTED_KINDS) }
  scope :not_over, ->(now = Time.current) { where(ends_at: now..) }
  scope :open_to_proposals, ->(now = Time.current) { meetup.where(starts_at: now..) }
  scope :over, ->(now = Time.current) { where(ends_at: ...now) }
  scope :ended_since, ->(time) { where(ends_at: time..) }
  scope :recordable, -> { over.meetup.or(where(id: Video.meetup_recordings.select(:event_id))) }
  scope :latest_first, -> { order(starts_at: :desc) }
  scope :soonest_first, -> { order(:starts_at, :id) }

  def self.next_meetup(now = Time.current) = not_over(now).meetup.soonest_first.first

  def recording = videos.min_by(&:id)

  def local_starts_at = starts_at.in_time_zone(time_zone)

  def local_ends_at = ends_at.in_time_zone(time_zone)

  def held_on = local_date

  def over?(now = Time.current) = ends_at < now

  def local_date = local_starts_at.to_date

  def place_name = host_company&.name || venue

  def fully_booked? = spots_remaining == 0

  def spots_left? = spots_remaining.to_i.positive?
end
