module PhotoAlbums
  class AlbumPreview < ApplicationViewComponentPreview
    self.default_preview_template = "photo_albums/album_preview/default"

    # @!group States
    def featured_with_author = render_with(album: build_photo_album(featured: true, author: "Bruno Bornsztein"))

    def other_album = render_with(album: build_photo_album(title: "Conference Film Roll 2", photos_count: 5))

    def without_description = render_with(album: build_photo_album(title: "Conference Film Roll 4", description: nil, photos_count: 3))
    # @!endgroup
  end
end
