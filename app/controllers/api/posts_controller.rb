class Api::PostsController < Api::RecordsController
  self.model = Post
  self.key_attribute = :slug
  self.writable_attributes = %i[slug title summary body look author_id event_id]
end
