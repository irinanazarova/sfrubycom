class Api::CompaniesController < Api::RecordsController
  self.model = Company
  self.key_attribute = :slug
  self.writable_attributes = %i[name slug url ruby_product yc startups_on_rails_interview description founded_year funding_stage funding funding_url valuation_usd valuation_url news news_url industry growth_stage logo_shape]
end
