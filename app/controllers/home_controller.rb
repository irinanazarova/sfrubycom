class HomeController < ApplicationController
  include GuestCached

  RECAP_YEAR = 2026

  def show
    @conference = Conference.upcoming
    @ticket_tier = @conference&.current_ticket_tier
    @sponsored_conference = Conference.sponsored.latest
    @ticker_tiers = @sponsored_conference ? ticker_tiers(@sponsored_conference) : SponsorTier.none
    listed_jobs = Job.listed.newest_first.select(:id, :company_id, :title, :entry_level, :slug, :location).includes(:company).to_a
    @skyline = Job::Skyline.new(listed_jobs)
    @shortlist = Job::Shortlist.new(listed_jobs)
    @latest_post = Post.published.newest_first.first
    @latest_recording = Video.meetup_recordings.newest_first.includes(chapters: {talk: {speakers: [:person, :company]}}).first
    @lowest_sponsorship_usd = @conference&.lowest_sponsorship_usd
    @recap_conference = Conference.find_by(year: RECAP_YEAR)
    @recap_videos = @recap_conference ? recap_videos(@recap_conference) : Video.none
    @next_meetup = Event.next_meetup
    @more_upcoming = Event.not_over.soonest_first.excluding(@next_meetup)
    @soonest_conference = Conference.soonest

    respond_to do |format|
      format.html { @crowd = @recap_conference ? crowd(@recap_conference) : CloudCard.none }
      format.md { @upcoming_events = Event.not_over.soonest_first.to_a }
    end
  end

  private

  def ticker_tiers(conference) = conference.sponsor_tiers.with_company_logos.includes(sponsorships: {company: {logo_on_dark_attachment: :blob}})

  def crowd(conference) = conference.cloud_cards.daily_crowd(conference.local_today).preload(:sprite_blob, team: :company)

  def recap_videos(conference) = conference.videos.with_talks.in_stage_order.includes(chapters: {talk: {speakers: [:person, :company]}})
end
