class Conference < ApplicationRecord
  include Attendable
  include Revisable

  FIRST_YEAR = 2025

  has_many :sponsor_tiers, -> { order(:position) }, dependent: :destroy, inverse_of: :conference
  has_many :sponsorships, through: :sponsor_tiers
  has_many :sponsor_packages, -> { order(:position) }, dependent: :destroy, inverse_of: :conference
  has_many :photo_albums, dependent: :nullify
  has_many :teams, class_name: "Conference::Team", dependent: :destroy, inverse_of: :conference
  has_many :cloud_cards, through: :teams
  has_many :ticket_tiers, -> { order(:position) }, dependent: :destroy, inverse_of: :conference
  has_many :videos, dependent: :nullify
  has_many :events, dependent: :nullify
  has_many :days, -> { order(:date) }, class_name: "Conference::Day", dependent: :delete_all, inverse_of: :conference
  has_many :schedule_blocks, dependent: :destroy, inverse_of: :conference
  has_many :talks, dependent: :restrict_with_error, inverse_of: :conference
  has_many :crew_members, class_name: "Conference::CrewMember", dependent: :destroy, inverse_of: :conference

  validates :year, :name, :starts_on, :ends_on, :venue, :luma_url, presence: true
  validates :year, uniqueness: true
  validates :luma_id, uniqueness: true, allow_nil: true
  validates :time_zone, inclusion: {in: TZInfo::Timezone.all_identifiers}
  validates :luma_url, format: {with: HTTPS_URL}
  validates :ends_on, comparison: {greater_than_or_equal_to: :starts_on, message: :before_start}, allow_nil: true, if: :starts_on?

  scope :not_over, ->(today = Date.current) { where(ends_on: today..) }
  scope :over, ->(now = Time.current) { where(ends_on: ...now.to_date) }
  scope :ended_since, ->(time) { where(ends_on: time.to_date..) }
  scope :sponsored, -> { where(id: SponsorTier.sponsoring.where.associated(:sponsorships).select(:conference_id)) }

  def self.upcoming(today = Date.current) = soonest(today) || latest

  def self.soonest(today = Date.current) = not_over(today).order(:starts_on).first

  def self.latest = order(:starts_on).last

  def held_on = starts_on

  def over?(now = Time.current) = ends_on < now.in_time_zone(time_zone).to_date

  def edition = year - FIRST_YEAR + 1

  def previous = Conference.find_by(year: year - 1)

  def next = Conference.find_by(year: year + 1)

  def sponsors_count = sponsorships.merge(SponsorTier.sponsoring).distinct.count(:company_id)

  def lowest_sponsorship_usd = sponsor_packages.select(&:available?).filter_map(&:price_usd).min

  def local_today = Time.find_zone!(time_zone).today

  def current_ticket_tier(today = local_today) = ticket_tiers.available(today).first

  def day_number(date) = (date - starts_on).to_i + 1

  def ticket_url(placement) = "#{luma_url}?#{luma_tracking_params(placement).to_query}"

  private

  def luma_tracking_params(placement) = {utm_source: "sfruby-#{placement}", utm_medium: "site", utm_campaign: "conf#{year}"}
end
