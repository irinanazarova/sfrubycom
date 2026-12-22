class Avo::Resources::Conference < Avo::BaseResource
  self.icon = "tabler/outline/microphone-2"
  self.title = :name
  self.default_sort_column = :year

  def fields
    field :id, as: :id
    field :year, as: :number
    field :name, as: :text, link_to_record: true
    field :starts_on, as: :date
    field :ends_on, as: :date
    field :venue, as: :text
    field :time_zone, as: :text, hide_on: :index
    field :luma_url, as: :text, name: "Luma URL", hide_on: :index, help: "The ticket page; every ticket link adds its placement to it"
    field :ticket_tiers, as: :has_many
    field :sponsor_packages, as: :has_many
    field :sponsor_tiers, as: :has_many
    field :teams, as: :has_many, use_resource: Avo::Resources::ConferenceTeam, name: "Teams in the room"
    field :days, as: :has_many
    field :schedule_blocks, as: :has_many
    field :crew_members, as: :has_many
  end
end
