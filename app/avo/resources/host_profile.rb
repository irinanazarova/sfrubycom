class Avo::Resources::HostProfile < Avo::BaseResource
  self.icon = "tabler/outline/building-community"
  self.title = -> { record.company.name }
  self.includes = [:company]

  def fields
    field :id, as: :id
    field :company, as: :belongs_to
    field :tag, as: :text, help: "\"Built with Rails\" only when the product runs on Rails"
    field :summary, as: :text
    field :ruby_connection, as: :text, hide_on: :index
    field :founders, as: :text, hide_on: :index
    field :leadership, as: :text, hide_on: :index
    field :product, as: :textarea, hide_on: :index
    field :history, as: :textarea, hide_on: :index
    field :ruby_ecosystem, as: :textarea, hide_on: :index
    field :ruby_source_url, as: :text, hide_on: :index
    field :ruby_source_label, as: :text, hide_on: :index
  end
end
