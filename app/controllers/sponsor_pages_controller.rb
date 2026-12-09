class SponsorPagesController < ApplicationController
  CONFERENCE_YEAR = 2026

  def show
    @conference = Conference.find_by!(year: CONFERENCE_YEAR)
    @packages = @conference.sponsor_packages
    @tiers = @conference.sponsor_tiers.includes(sponsorships: {company: {logo_attachment: :blob}})
    @previous_conference = @conference.previous
  end
end
