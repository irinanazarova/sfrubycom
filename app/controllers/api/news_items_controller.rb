class Api::NewsItemsController < Api::RecordsController
  self.model = NewsItem
  self.key_attribute = :slug
  self.writable_attributes = %i[slug published_on headline summary url category source company_id position]
end
