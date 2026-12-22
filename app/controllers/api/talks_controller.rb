class Api::TalksController < Api::RecordsController
  self.model = Talk
  self.key_attribute = :slug
  self.writable_attributes = %i[slug title cfp_title kind description cfp_abstract conference_id event_id company_id]
end
