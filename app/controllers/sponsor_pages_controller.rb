class SponsorPagesController < ApplicationController
  include GuestCached

  ARCHIVED_ACTIONS = %w[sponsors_2025 sponsor_2026].freeze

  layout -> { ARCHIVED_ACTIONS.include?(action_name) ? "archive" : "application" }

  def sponsors_2025
    @conference = Conference.find_by!(year: 2025)
    @packages = @conference.sponsor_packages.reorder(price_usd: :desc)
    @tiers = @conference.sponsor_tiers.with_company_logos
  end

  def sponsor_2026
    @conference = Conference.find_by!(year: 2026)
    @packages = @conference.sponsor_packages
    @tiers = @conference.sponsor_tiers.with_company_logos
    @sponsors_count_2025 = sponsors_count_2025
    @room = Conference::Room.of(@conference)
  end

  def sponsor_2027
    @conference = Conference.find_by!(year: 2027)
    @packages = @conference.sponsor_packages
    @previous_conference = @conference.previous
    @previous_tiers = @previous_conference ? @previous_conference.sponsor_tiers.with_company_logos : SponsorTier.none
    @room = Conference::Room.of(@previous_conference) if @previous_conference
    @sponsors_count_2025 = sponsors_count_2025
  end

  private

  def sponsors_count_2025 = Conference.find_by(year: 2025)&.sponsors_count.to_i
end
