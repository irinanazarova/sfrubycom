class Api::HostProfilesController < Api::RecordsController
  self.model = HostProfile
  self.writable_attributes = %i[company_id summary ruby_connection tag founders leadership product history ruby_ecosystem ruby_source_url ruby_source_label]
end
