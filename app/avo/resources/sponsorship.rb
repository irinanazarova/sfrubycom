class Avo::Resources::Sponsorship < Avo::BaseResource
  self.icon = "tabler/outline/heart-handshake"
  self.includes = [:company, :sponsor_tier]

  def fields
    field :id, as: :id
    field :company, as: :belongs_to
    field :sponsor_tier, as: :belongs_to
    field :position, as: :number, help: "The order in the tier: lower comes first"
  end
end
