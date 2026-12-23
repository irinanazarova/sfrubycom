class Avo::Resources::ScheduleBlock < Avo::BaseResource
  self.icon = "tabler/outline/calendar-time"
  self.title = :title
  self.includes = [:conference]
  self.default_sort_column = :starts_at

  def fields
    field :id, as: :id
    field :conference, as: :belongs_to
    field :kind, as: :select, enum: ::ScheduleBlock.kinds,
      help: "keynote and talks show their talks as slots; the other kinds show the title"
    field :starts_at, as: :date_time, timezone: AppConfig.time_zone
    field :ends_at, as: :date_time, timezone: AppConfig.time_zone
    field :title, as: :text, link_to_record: true, help: "Required for every kind but keynote and talks"
    field :audience, as: :select, enum: ::ScheduleBlock.audiences, include_blank: true,
      help: "Who the block is for: small teams and big teams swap between talks and conversation groups"
    field :track, as: :select, enum: ::ScheduleBlock.tracks, include_blank: true, help: "The room, when blocks run in parallel"
    field :host_name, as: :text, hide_on: :index, help: "Who leads a pause block, such as the welcome words"
    field :location, as: :text, hide_on: :index
    field :description, as: :textarea, hide_on: :index
    field :url, as: :text, hide_on: :index, help: "An https:// or mailto: link; a luma.com link shows as RSVP on Luma, and as See on Luma once the block is over"
    field :slots, as: :has_many
    field :conversation_group, as: :has_one
  end
end
