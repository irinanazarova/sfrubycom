class Avo::Resources::Video < Avo::BaseResource
  self.icon = "tabler/outline/brand-youtube"
  self.title = :title
  self.includes = [:event]

  def fields
    field :id, as: :id
    field :title, as: :text, readonly: true, help: "Imported from the Astro site until /videos moves"
    field :youtube_id, as: :text, readonly: true
    field :event, as: :belongs_to, readonly: true
    field :talks, as: :has_many, through: :chapters, readonly: true
  end
end
