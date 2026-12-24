class VideosController < ApplicationController
  include GuestCached

  def index
    videos = Video.includes(:conference, :event, :presenter_company, chapters: {talk: {speakers: [:person, :company]}})
    @playlist = Video::Playlist.new(videos, filters: params.permit(*Video::Playlist::PARAMS).to_h)
  end
end
