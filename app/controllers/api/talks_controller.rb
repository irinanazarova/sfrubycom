class Api::TalksController < Api::RecordsController
  self.model = Talk
  self.key_attribute = :slug
  self.writable_attributes = %i[slug title kind description conference_id event_id company_id]
end
