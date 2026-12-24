class Avo::Resources::ConferenceDay < Avo::BaseResource
  self.model_class = "Conference::Day"
  self.icon = "tabler/outline/calendar"
  self.title = :date
  self.includes = [:conference]
  self.default_sort_column = :date

  def fields
    field :id, as: :id
    field :conference, as: :belongs_to
    field :date, as: :date, link_to_record: true
    field :theme, as: :text, help: "The heading of the day on the schedule"
    field :tagline, as: :textarea, hide_on: :index
    field :links, as: :code, language: "javascript", hide_on: :index,
      format_using: -> { value.is_a?(String) ? value : JSON.pretty_generate(value) },
      update_using: -> { Conference::Day.parse_links(value) },
      help: "The buttons under the day: a list of {\"label\": ..., \"url\": ...}; a mailto: url opens the mail app"
  end
end
