class NewsItem::Reaction < ApplicationRecord
  include Revisable

  belongs_to :news_item

  validates :title, :author, :url, presence: true
end
