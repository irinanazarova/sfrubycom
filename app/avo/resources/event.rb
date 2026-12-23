class Avo::Resources::Event < Avo::BaseResource
  self.icon = "tabler/outline/calendar-event"
  self.title = :name
  self.includes = [:host_company, :conference]
  self.default_sort_column = :starts_at
  self.default_sort_direction = :desc

  def fields
    field :id, as: :id
    field :name, as: :text, readonly: true, help: "From Luma"
    field :starts_at, as: :date_time, readonly: true, timezone: AppConfig.time_zone
    field :venue, as: :text, readonly: true, hide_on: :index
    field :luma_url, as: :text, readonly: true, hide_on: :index
    field :kind, as: :select, enum: ::Event.kinds, help: "Meetup, workshop and hackathon feature the jobs of the host for a year. A Luma event with an unusual name arrives as community: correct it here"
    field :host_company, as: :belongs_to, help: "The company that hosted it. For a year after a meetup, a workshop or a hackathon, its jobs are featured on /jobs. The host of a meetup or a workshop shows on /meetup once it has a host profile"
    field :conference, as: :belongs_to
    field :featured, as: :boolean
    field :check_ins_imported_at, as: :date_time, readonly: true, hide_on: :index, help: "When the check-ins and the hosts last came from Luma"
    field(:check_ins_count, as: :number, name: "Check-ins", only_on: :show) { record.check_ins.size }
    field(:hostings_count, as: :number, name: "Hosts on Luma", only_on: :show) { record.hostings.size }
    field :talks, as: :has_many
  end
end
