class Api::TicketTiersController < Api::RecordsController
  self.model = TicketTier
  self.writable_attributes = %i[conference_id name price_usd ends_on on_sale position]
end
