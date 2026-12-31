class Avo::Resources::Proposal < Avo::BaseResource
  self.icon = "tabler/outline/microphone-2"
  self.includes = %i[user events]
  self.default_sort_column = :created_at

  def fields
    field :id, as: :id, link_to_record: true
    field :title, as: :text, readonly: true, link_to_record: true
    field :speaker_name, as: :text, readonly: true
    field :company_name, as: :text, readonly: true
    field :duration_minutes, as: :number, readonly: true
    field(:dates, as: :text, readonly: true) { [*record.events.map { it.local_date.strftime("%b %-d") }, *("later" if record.open_to_later_dates?)].join(", ") }
    field :description, as: :textarea, readonly: true, hide_on: :index
    field(:links, as: :textarea, readonly: true, hide_on: :index) { record.links_text }
    field(:email, as: :text, readonly: true, hide_on: :index) { record.user.email }
    field :user, as: :belongs_to, readonly: true
    field :created_at, as: :date_time, readonly: true
    field :withdrawn_at, as: :date_time, readonly: true
  end
end
