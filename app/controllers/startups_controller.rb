class StartupsController < ApplicationController
  include GuestCached

  def index
    @startups = Company.listed_startups.demos_first.with_attached_logo.includes(:listed_jobs, demo_talks: {video_chapter: :video})
  end
end
