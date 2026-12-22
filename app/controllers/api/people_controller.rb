class Api::PeopleController < Api::RecordsController
  self.model = Person
  self.key_attribute = :slug
  self.writable_attributes = %i[name slug]
  self.hidden_attributes = %i[user_id]
end
