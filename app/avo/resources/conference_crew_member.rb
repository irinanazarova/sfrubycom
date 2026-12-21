class Avo::Resources::ConferenceCrewMember < Avo::BaseResource
  self.model_class = "Conference::CrewMember"
  self.icon = "tabler/outline/users-group"
  self.title = :id
  self.includes = [:conference, :person]

  def fields
    field :id, as: :id
    field :conference, as: :belongs_to
    field :person, as: :belongs_to, searchable: true
    field :role, as: :select, enum: ::Conference::CrewMember.roles
    field :cloud_card_url, as: :text, name: "Cloud Card URL", hide_on: :index, help: "Where the sprite links"
    field :sprite, as: :file, is_image: true
  end
end
