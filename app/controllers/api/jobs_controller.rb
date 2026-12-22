class Api::JobsController < Api::RecordsController
  self.model = Job
  self.key_attribute = :slug
  self.writable_attributes = %i[slug company_id title location employment_type salary description chips url tracking_query posted_on entry_level featured]
end
