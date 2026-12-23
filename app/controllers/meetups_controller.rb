class MeetupsController < ApplicationController
  include GuestCached

  LATEST_RECORDINGS_COUNT = 2

  def show
    @next_meetup = Event.next_meetup
    @more_upcoming = Event.not_over.soonest_first.excluding(@next_meetup)
    @conference = Conference.soonest
    @recordings = Video.meetup_recordings.newest_first.limit(LATEST_RECORDINGS_COUNT)
      .includes(event: :host_company, chapters: {talk: {speakers: [:person, :company]}})
    @hosts = Company.most_hosting_first.where.associated(:host_profile).preload(:host_profile, :open_source_projects, :listed_jobs).with_attached_logo
  end
end
