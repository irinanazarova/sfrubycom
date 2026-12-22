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
    field :position, as: :number, hide_on: :index, help: "The order among the videos of one day: lower ran first on stage"
    field :duration_seconds, as: :number, hide_on: :index, name: "Duration (seconds)", help: "Blank when it is not known"
    field :talks, as: :has_many, through: :chapters, visible: -> { resource.record&.conference_id }
  end
end
