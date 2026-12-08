class Api::ConferencesController < Api::RecordsController
  self.model = Conference
  self.key_attribute = :year
  self.writable_attributes = %i[year name starts_on ends_on time_zone venue luma_url]
end
