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
    field :price_label, as: :text, hide_on: :index, help: "Shown in place of a blank price: \"With Ruby or Pickaxe\". Blank shows \"Custom quote\""
    field :contact_label, as: :text, hide_on: :index, help: "The button that opens the inquiry email: \"Ask about hosting\". Blank shows \"Ask about\" and the name on /sponsor-2027, \"Contact\" on /sponsor-2026"
    field :payment_url, as: :text, hide_on: :index, name: "Payment link", help: "The Stripe payment link of this year; blank shows only Contact"
    field :summary, as: :text, hide_on: :index
    field :badge, as: :text, hide_on: :index, help: "A short label in the corner of the card: \"Most visibility\""
    field :featured, as: :boolean
    field :benefits, as: :tags, hide_on: :index, help: "One benefit per tag, in order"
    field :on_sale, as: :boolean, help: "Off: no sponsor page offers its payment link. After the conference, no page offers it either way"
    field :slots, as: :number, help: "How many sponsors the package takes; blank for no limit"
    field :slots_claimed, as: :number, help: "How many of the slots are taken; sold out when it reaches the slots"
    field :position, as: :number, help: "The order on the page: lower comes first"
  end
end
