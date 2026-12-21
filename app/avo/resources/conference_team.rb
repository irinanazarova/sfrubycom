class Avo::Resources::ConferenceTeam < Avo::BaseResource
  self.model_class = ::Conference::Team
  self.icon = "tabler/outline/users-group"
  self.includes = [:company, :conference]

  def fields
    field :id, as: :id
    field :company, as: :belongs_to
    field :conference, as: :belongs_to
    field :attendees_count, as: :number, name: "Attendees", help: "How many people from the company had a ticket: more people make the island bigger"
    field :cloud_cards_count, as: :number, name: "Cloud Cards", only_on: [:index, :show]
    field :cloud_cards, as: :has_many
  end
end
