class Api::NewsItemReactionsController < Api::RecordsController
  self.model = NewsItem::Reaction
  self.writable_attributes = %i[news_item_id title author url position]
end
