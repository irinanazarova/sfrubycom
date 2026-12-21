class Conference < ApplicationRecord
  include Revisable

  FIRST_YEAR = 2025

  has_many :sponsor_tiers, -> { order(:position) }, dependent: :destroy, inverse_of: :conference
  has_many :sponsorships, through: :sponsor_tiers
  has_many :sponsor_packages, -> { order(:position) }, dependent: :destroy, inverse_of: :conference
  has_many :days, -> { order(:date) }, class_name: "Conference::Day", dependent: :delete_all, inverse_of: :conference
  has_many :schedule_blocks, dependent: :destroy, inverse_of: :conference
  has_many :talks, dependent: :restrict_with_error, inverse_of: :conference
  has_many :crew_members, class_name: "Conference::CrewMember", dependent: :destroy, inverse_of: :conference

  validates :year, :name, :starts_on, :ends_on, :venue, :luma_url, presence: true
  validates :year, uniqueness: true
  validates :time_zone, inclusion: {in: TZInfo::Timezone.all_identifiers}
  validates :luma_url, format: {with: %r{\Ahttps://\S+\z}}
  validates :ends_on, comparison: {greater_than_or_equal_to: :starts_on, message: :before_start}, allow_nil: true, if: :starts_on?

  scope :not_over, ->(today = Date.current) { where(ends_on: today..) }

  def self.upcoming(today = Date.current) = soonest(today) || latest

  def self.soonest(today = Date.current) = not_over(today).order(:starts_on).first

  def self.latest = order(:starts_on).last

  def edition = year - FIRST_YEAR + 1

  def previous = Conference.find_by(year: year - 1)

  def next = Conference.find_by(year: year + 1)

  def sponsors_count = sponsorships.merge(SponsorTier.sponsoring).distinct.count(:company_id)

  def ticket_url(placement) = "#{luma_url}?#{luma_tracking_params(placement).to_query}"

  private

  def luma_tracking_params(placement) = {utm_source: "sfruby-#{placement}", utm_medium: "site", utm_campaign: "conf#{year}"}
end
