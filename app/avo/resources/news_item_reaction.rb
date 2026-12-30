class Avo::Resources::NewsItemReaction < Avo::BaseResource
  self.model_class = ::NewsItem::Reaction
  self.icon = "tabler/outline/mood-smile"
  self.title = :title

  def fields
    field :id, as: :id
    field :news_item, as: :belongs_to
    field :author, as: :text
    field :title, as: :text, link_to_record: true
    field :url, as: :text, name: "Link"
    field :position, as: :number
  end
end
