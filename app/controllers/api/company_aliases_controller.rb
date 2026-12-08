class Api::CompanyAliasesController < Api::RecordsController
  self.model = Company::Alias
  self.writable_attributes = %i[name company_id]
end
