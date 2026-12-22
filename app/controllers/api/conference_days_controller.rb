class Api::ConferenceDaysController < Api::RecordsController
  self.model = Conference::Day
  self.writable_attributes = %i[conference_id date theme tagline]
end
