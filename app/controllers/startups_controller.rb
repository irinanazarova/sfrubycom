class StartupsController < ApplicationController
  def index
    @startups = Company.listed_startups.demos_first.with_attached_logo.includes(:live_jobs, demo_talks: {video_chapter: :video})
  end
end
