class Api::ConferenceCrewMembersController < Api::RecordsController
  self.model = Conference::CrewMember
  self.writable_attributes = %i[conference_id person_id role cloud_card_url]
end
