class SponsorPagesController < ApplicationController
  def sponsors_2025
    @conference = Conference.find_by!(year: 2025)
    @packages = @conference.sponsor_packages
    @tiers = sponsor_tiers(@conference)
  end

  def sponsor_2026
    @conference = Conference.find_by!(year: 2026)
    @packages = @conference.sponsor_packages
    @tiers = sponsor_tiers(@conference)
    @sponsors_count_2025 = sponsors_count_2025
  end

  def sponsor_2027
    @conference = Conference.find_by!(year: 2027)
    @packages = @conference.sponsor_packages
    @previous_conference = @conference.previous
    @previous_tiers = @previous_conference ? sponsor_tiers(@previous_conference) : SponsorTier.none
    @sponsors_count_2025 = sponsors_count_2025
  end

  private

  def sponsors_count_2025 = Conference.find_by(year: 2025)&.sponsors_count.to_i

  def sponsor_tiers(conference) = conference.sponsor_tiers.includes(sponsorships: {company: {logo_attachment: :blob}})
end
