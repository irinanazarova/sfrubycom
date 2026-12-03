class Conference < ApplicationRecord
  validates :year, :name, :starts_on, :ends_on, :venue, :luma_url, presence: true
  validates :year, uniqueness: true
  validates :luma_url, format: {with: %r{\Ahttps://}}
  validate :ends_after_start

  # The conference that the site sells: the next one to end, or the last one when none is ahead
  def self.upcoming(today = Date.current) = where(ends_on: today..).order(:starts_on).first || order(:starts_on).last

  # Every link to a ticket page carries the placement in utm_source, the only UTM that Luma keeps for each
  # registration; utm_campaign tells the years apart
  def ticket_url(placement)
    "#{luma_url}?#{{utm_source: "sfruby-#{placement}", utm_medium: "site", utm_campaign: "conf#{year}"}.to_query}"
  end

  private

  def ends_after_start
    errors.add(:ends_on, :before_start) if starts_on && ends_on && ends_on < starts_on
  end
end
