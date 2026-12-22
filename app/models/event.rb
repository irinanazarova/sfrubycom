class Event < ApplicationRecord
  include Revisable

  KINDS = %w[meetup workshop hackathon social community].freeze

  belongs_to :host_company, class_name: "Company", optional: true, inverse_of: :hosted_events
  belongs_to :conference, optional: true
  has_many :talks, dependent: :restrict_with_error
  has_many :videos, dependent: :nullify
  has_many :photo_albums, dependent: :nullify

  HOSTED_KINDS = %w[meetup workshop].freeze
  COVER_URL_FORMAT = %r{\Ahttps://\S+\z}
  UTC_DATE_SPREAD_DAYS = 1

  enum :kind, KINDS.index_with(&:itself), validate: true

  scope :hosted, -> { where(kind: HOSTED_KINDS) }
  scope :not_over, ->(now = Time.current) { where(ends_at: now..).order(:starts_at) }

  def self.next_meetup(now = Time.current) = not_over(now).meetup.first

  validates :luma_id, :luma_url, :name, :starts_at, :ends_at, :time_zone, presence: true
  validates :luma_id, :luma_url, uniqueness: true
  validates :time_zone, inclusion: {in: TZInfo::Timezone.all_identifiers}
  validates :cover_url, format: {with: COVER_URL_FORMAT}, allow_blank: true
  validates :spots_remaining, numericality: {only_integer: true, greater_than_or_equal_to: 0}, allow_nil: true
  validates :ends_at, comparison: {greater_than_or_equal_to: :starts_at}, if: -> { starts_at && ends_at }

  def self.on_local_date(date)
    where(starts_at: (date - UTC_DATE_SPREAD_DAYS).beginning_of_day..(date + UTC_DATE_SPREAD_DAYS).end_of_day).find { it.local_date == date }
  end

  def local_starts_at = starts_at.in_time_zone(time_zone)

  def local_ends_at = ends_at.in_time_zone(time_zone)

  def local_date = local_starts_at.to_date

  def fully_booked? = spots_remaining == 0

  def spots_left? = spots_remaining.to_i.positive?
end
