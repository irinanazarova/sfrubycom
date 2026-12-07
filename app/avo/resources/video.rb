class Avo::Resources::Video < Avo::BaseResource
  self.icon = "tabler/outline/brand-youtube"
  self.title = :title
  self.includes = [:event, :conference]
  self.default_sort_column = :recorded_on

  def fields
    field :id, as: :id
    field :title, as: :text, readonly: true, link_to_record: true, help: "Imported from the Astro site until /videos moves"
    field :youtube_id, as: :text, readonly: true, name: "YouTube ID"
    field :recorded_on, as: :date, readonly: true, help: "The day of the meetup or the conference; an interview's YouTube publish date"
    field :event, as: :belongs_to, readonly: true
    field :conference, as: :belongs_to, readonly: true
    field :series, as: :text, readonly: true, hide_on: :index
    field :presenter_name, as: :text, readonly: true, hide_on: :index
    field :presenter_role, as: :text, readonly: true, hide_on: :index
    field :presenter_company, as: :belongs_to, readonly: true, hide_on: :index, use_resource: Avo::Resources::Company
    field :interviewer_name, as: :text, readonly: true, hide_on: :index
    field :summary, as: :textarea, readonly: true, hide_on: :index
    field :description, as: :textarea, readonly: true, hide_on: :index
    field :talks, as: :has_many, through: :chapters, readonly: true
  end
end
