class Avo::Resources::SponsorTier < Avo::BaseResource
  self.icon = "tabler/outline/coin"
  self.title = :name
  self.includes = [:conference]
  self.default_sort_column = :position

  def fields
    field :id, as: :id
    field :name, as: :text, readonly: true, link_to_record: true, help: "Imported from the Astro site until the sponsor pages move"
    field :conference, as: :belongs_to, readonly: true
    field :position, as: :number, readonly: true
    field :job_board, as: :boolean, readonly: true, help: "Its sponsors' jobs come first on the job board"
    field :sponsorships, as: :has_many, readonly: true
  end
end
