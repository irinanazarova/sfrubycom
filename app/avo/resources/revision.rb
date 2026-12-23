class Avo::Resources::Revision < Avo::BaseResource
  self.icon = "tabler/outline/history"
  self.default_sort_column = :created_at

  def fields
    field :id, as: :id
    field :created_at, as: :date_time, readonly: true
    field :action, as: :text, readonly: true
    field :record_type, as: :text, readonly: true
    field :record_id, as: :number, readonly: true
    field :author_name, as: :text, readonly: true
    field :api_token, as: :belongs_to, readonly: true
    field :user, as: :belongs_to, readonly: true, help: "The recruiter who changed a job of their company"
    field :changeset, as: :code, language: "javascript", readonly: true, format_using: -> { JSON.pretty_generate(value) }
  end
end
