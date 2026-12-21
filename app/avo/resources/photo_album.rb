class Avo::Resources::PhotoAlbum < Avo::BaseResource
  self.icon = "tabler/outline/photo"
  self.title = :title
  self.includes = [:conference, :event]
  self.default_sort_column = :position

  def fields
    field :id, as: :id
    field :title, as: :text, link_to_record: true
    field :slug, as: :text, hide_on: :index, help: "The album's folder in the photo bucket, and its key in the API"
    field :description, as: :textarea, hide_on: :index
    field :author, as: :text, help: "The photographer, shown as \"by\" after the description; blank for none"
    field :conference, as: :belongs_to, help: "The conference the photos are from; blank for a meetup album"
    field :event, as: :belongs_to, help: "The meetup or event the photos are from; blank for a conference album"
    field :featured, as: :boolean, help: "On: the album comes first on /photos, with the larger heading"
    field :photo_urls, as: :tags, hide_on: :index, help: "One https URL per photo, in order"
    field :photos_count, as: :number, only_on: :index, name: "Photos"
    field :position, as: :number, help: "The order on /photos: lower comes first"
  end
end
