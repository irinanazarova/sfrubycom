class Api::SponsorshipsController < Api::RecordsController
  self.model = Sponsorship
  self.writable_attributes = %i[sponsor_tier_id company_id position]
end
