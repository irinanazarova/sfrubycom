class HomeController < ApplicationController
  include GuestCached

  def show
    @conference = Conference.upcoming
    @ticket_tier = @conference&.current_ticket_tier
    @sponsored_conference = Conference.sponsored.latest
    @ticker_tiers = @sponsored_conference ? @sponsored_conference.sponsor_tiers.with_company_logos : SponsorTier.none
    @opening_address = Video.opening_address_2026
    @report = BenchmarkReport.ruby_vs_python
    @shortlist = Job::Shortlist.new(Job.listed.newest_first.select(:id, :company_id, :title, :entry_level, :slug, :location).includes(:company))
    @latest_post = Post.published.newest_first.first
    @latest_recording = Video.meetup_recordings.newest_first.includes(chapters: {talk: {speakers: [:person, :company]}}).first
    @next_meetup = Event.next_meetup

    respond_to do |format|
      format.html { @more_upcoming = Event.not_over.soonest_first.excluding(@next_meetup).to_a }
      format.md { @upcoming_events = Event.not_over.soonest_first.to_a }
    end
  end
end
