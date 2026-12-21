class Avo::Resources::NewsItem < Avo::BaseResource
  self.icon = "tabler/outline/news"
  self.title = :headline
  self.default_sort_column = :published_on

  def fields
    field :id, as: :id
    field :headline, as: :text, link_to_record: true
    field :published_on, as: :date
    field :category, as: :select, enum: ::NewsItem.categories
    field :source, as: :text
    field :company, as: :belongs_to, help: "The company the news is about, if it is on the site"
    field :position, as: :number, hide_on: :index, help: "The order among the news of one day: lower comes first; news with the same position show the newest first"
    field :slug, as: :text, hide_on: :index, help: "A short id: the RSS guid is sfruby-news-<slug>, so keep it once published"
    field :url, as: :text, hide_on: :index, name: "Link"
    field :summary, as: :textarea, hide_on: :index, help: "The page shows the first sentence; the RSS feed shows all of it"
    field :reactions, as: :has_many, use_resource: Avo::Resources::NewsItemReaction
  end
end
