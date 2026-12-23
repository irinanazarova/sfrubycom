class Avo::Resources::Impersonation < Avo::BaseResource
  self.icon = "tabler/outline/eye"
  self.includes = %i[organizer user]
  self.default_sort_column = :created_at

  def fields
    field :id, as: :id
    field :organizer, as: :belongs_to, readonly: true
    field :user, as: :belongs_to, readonly: true
    field :created_at, as: :date_time, readonly: true, name: "Started at"
    field :ended_at, as: :date_time, readonly: true, help: "Blank: it ended by itself after #{::Impersonation::TTL.in_minutes.to_i} minutes"
  end
end
