class PhotoAlbumsController < ApplicationController
  def index
    @albums = PhotoAlbum.featured_first
  end
end
