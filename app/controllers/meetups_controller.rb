class MeetupsController < ApplicationController
  LATEST_RECORDINGS_COUNT = 2

  def show
    not_over = Event.not_over.to_a
    @next_meetup = not_over.find(&:meetup?)
    @more_upcoming = not_over - [@next_meetup]
    @conference = Conference.soonest
    @recordings = Video.meetup_recordings.newest_first.limit(LATEST_RECORDINGS_COUNT)
      .includes(event: :host_company, chapters: {talk: {speakers: [:person, :company]}})
    @hosts = Company.most_hosting_first.where.associated(:host_profile).includes(:host_profile, :open_source_projects, :live_jobs).with_attached_logo
  end
end
