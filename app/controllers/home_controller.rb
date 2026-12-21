class HomeController < ApplicationController
  RECAP_YEAR = 2026

  def show
    @conference = Conference.upcoming
    @ticket_tier = @conference&.current_ticket_tier
    @sponsored_conference = Conference.sponsored.latest
    @ticker_tiers = @sponsored_conference ? ticker_tiers(@sponsored_conference) : SponsorTier.none
    @recap_conference = Conference.find_by(year: RECAP_YEAR)
    @recap_videos = Video.where(conference: @recap_conference).where.associated(:chapters).order(:recorded_on, :position)
      .includes(chapters: {talk: {speakers: [:person, :company]}})
    not_over = Event.not_over.to_a
    @next_meetup = not_over.find(&:meetup?)
    @more_upcoming = not_over - [@next_meetup]
    @soonest_conference = Conference.soonest
  end

  private

  def ticker_tiers(conference) = conference.sponsor_tiers.includes(sponsorships: {company: [{logo_attachment: :blob}, {logo_on_dark_attachment: :blob}]})
end
