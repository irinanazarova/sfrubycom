class Api::PhotoAlbumsController < Api::RecordsController
  self.model = PhotoAlbum
  self.key_attribute = :slug
  self.writable_attributes = %i[slug title description author conference_id event_id featured photo_urls position]
end
