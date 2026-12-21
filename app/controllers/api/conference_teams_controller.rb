class Api::ConferenceTeamsController < Api::RecordsController
  self.model = Conference::Team
  self.writable_attributes = %i[conference_id company_id attendees_count]
end
