class Avo::Resources::Person < Avo::BaseResource
  include Avo::FoundBySlug

  self.icon = "tabler/outline/user"
  self.title = :name

  def fields
    field :id, as: :id
    field :photo, as: :file, is_image: true, accept: "image/png,image/jpeg,image/webp"
    field :name, as: :text, link_to_record: true
    field :slug, as: :text
    field :user, as: :belongs_to, help: "The account of this person: their talks show on its profile. An accepted invitation sets it. Check the GitHub account before you set it by hand"
    field :talks, as: :has_many
  end
end
