class Avo::Resources::Sponsorship < Avo::BaseResource
  self.icon = "tabler/outline/heart-handshake"
  self.includes = [:company, :sponsor_tier]

  def fields
    field :id, as: :id
    field :company, as: :belongs_to, readonly: true
    field :sponsor_tier, as: :belongs_to, readonly: true
    field :position, as: :number, readonly: true
  end
end
