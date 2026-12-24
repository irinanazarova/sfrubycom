class PhotoAlbumsController < ApplicationController
  include GuestCached

  def index
    @albums = PhotoAlbum.featured_first
  end
end
