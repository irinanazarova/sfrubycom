class Avo::Resources::Job < Avo::BaseResource
  self.icon = "tabler/outline/briefcase"
  self.title = :title
  self.includes = [:company]

  def fields
    field :id, as: :id
    field :title, as: :text, readonly: true, link_to_record: true, help: "Imported from the Astro site until the job board moves"
    field :company, as: :belongs_to, readonly: true
    field :location, as: :text, readonly: true
    field :salary, as: :text, readonly: true
    field :posted_on, as: :date, readonly: true
    field :employment_type, as: :text, readonly: true, hide_on: :index
    field :chips, as: :tags, readonly: true, hide_on: :index
    field :entry_level, as: :boolean, readonly: true, hide_on: :index, help: "Empty: read from the title"
    field :featured, as: :boolean, readonly: true, hide_on: :index
    field :description, as: :textarea, readonly: true, hide_on: :index
    field :url, as: :text, readonly: true, hide_on: :index
    field :slug, as: :text, readonly: true, hide_on: :index
  end
end
