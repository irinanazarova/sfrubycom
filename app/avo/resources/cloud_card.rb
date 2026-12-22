class Avo::Resources::CloudCard < Avo::BaseResource
  self.icon = "tabler/outline/cloud"
  self.title = :person_name
  self.includes = [:team]
  self.attachments = [:sprite]
  self.default_sort_column = :position

  def fields
    field :id, as: :id
    field :sprite, as: :file, is_image: true, accept: "image/png,image/webp", help: "The character from the card, about 128px tall"
    field :person_name, as: :text, link_to_record: true, help: "The name the card shows"
    field :url, as: :text, name: "Card URL", help: "The card on clouds.sfruby.com"
    field :team, as: :belongs_to, use_resource: Avo::Resources::ConferenceTeam
    field :position, as: :number, help: "The order on the island: lower comes first"
  end
end
