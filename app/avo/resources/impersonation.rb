class Avo::Resources::Impersonation < Avo::BaseResource
  self.icon = "tabler/outline/eye"
  self.includes = %i[organizer user]
  self.default_sort_column = :created_at

  def fields
    field :id, as: :id
    field :organizer_name, as: :text, readonly: true, link_to_record: true
    field :organizer, as: :belongs_to, readonly: true, hide_on: :index
    field :user, as: :belongs_to, readonly: true, help: "Blank: the person deleted their account"
    field :created_at, as: :date_time, readonly: true, name: "Started at"
    field :ended_at, as: :date_time, readonly: true, name: "Stopped at", help: "Blank: nobody pressed Stop. It ends #{::Impersonation::TTL.in_minutes.to_i} minutes after the start at the latest"
  end
end
