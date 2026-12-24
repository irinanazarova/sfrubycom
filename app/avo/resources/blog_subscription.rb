class Avo::Resources::BlogSubscription < Avo::BaseResource
  self.icon = "tabler/outline/mail"
  self.title = :email
  self.default_sort_column = :created_at

  def fields
    field :id, as: :id
    field :email, as: :text, readonly: true, link_to_record: true
    field :created_at, as: :date_time, readonly: true, name: "Since"
  end
end
