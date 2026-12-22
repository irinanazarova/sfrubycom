class Avo::Resources::Video < Avo::BaseResource
  self.icon = "tabler/outline/brand-youtube"
  self.title = :title
  self.includes = [:event, :conference]
  self.default_sort_column = :recorded_on

  def fields
    field :id, as: :id
    field :title, as: :text, link_to_record: true
    field :youtube_id, as: :text, name: "YouTube ID"
    field :recorded_on, as: :date, help: "The day of the meetup or the conference; an interview's YouTube publish date"
    field :event, as: :belongs_to
    field :conference, as: :belongs_to
    field :series, as: :text, hide_on: :index
    field :presenter_name, as: :text, hide_on: :index
    field :presenter_role, as: :text, hide_on: :index
    field :presenter_company, as: :belongs_to, hide_on: :index, use_resource: Avo::Resources::Company
    field :interviewer_name, as: :text, hide_on: :index
    field :summary, as: :textarea, hide_on: :index
    field :description, as: :textarea, hide_on: :index
    field :talks, as: :has_many, through: :chapters, readonly: true
  end
end
