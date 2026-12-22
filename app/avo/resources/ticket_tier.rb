class Avo::Resources::TicketTier < Avo::BaseResource
  self.icon = "tabler/outline/ticket"
  self.title = :name
  self.includes = [:conference]
  self.default_sort_column = :position

  def fields
    field :id, as: :id
    field :name, as: :text, link_to_record: true, help: "As Luma names the ticket: \"Early bird\""
    field :conference, as: :belongs_to
    field :price_usd, as: :number, name: "Price (USD)"
    field :ends_on, as: :date, help: "The last day of sales, in the conference's time zone; blank for a tier with no deadline"
    field :on_sale, as: :boolean, help: "Off: sold out or closed before its last day"
    field :position, as: :number, help: "The order of sales: the home page quotes the first tier on sale"
  end
end
