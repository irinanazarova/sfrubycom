class Api::OpenSourceProjectsController < Api::RecordsController
  self.model = OpenSourceProject
  self.writable_attributes = %i[company_id name url description position]
end
