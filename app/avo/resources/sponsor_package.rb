class Avo::Resources::SponsorPackage < Avo::BaseResource
  self.icon = "tabler/outline/receipt"
  self.title = :name
  self.includes = [:conference]
  self.default_sort_column = :position

  def fields
    field :id, as: :id
    field :name, as: :text, link_to_record: true
    field :conference, as: :belongs_to
    field :emoji, as: :text, hide_on: :index
    field :price_usd, as: :number, name: "Price (USD)", help: "Blank for a package with no list price"
    field :payment_url, as: :text, hide_on: :index, name: "Payment link", help: "The Stripe payment link of this year; blank shows only Contact"
    field :summary, as: :text, hide_on: :index
    field :badge, as: :text, hide_on: :index, help: "A short label in the corner of the card: \"Most visibility\""
    field :featured, as: :boolean
    field :benefits, as: :tags, hide_on: :index, help: "One benefit per tag, in order"
    field :position, as: :number, help: "The order on the page: lower comes first"
  end
end
