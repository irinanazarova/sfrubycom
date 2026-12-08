class Api::EventsController < Api::RecordsController
  self.model = Event
  self.writable_attributes = %i[kind host_company_id conference_id featured]
end
