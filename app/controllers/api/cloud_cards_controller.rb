class Api::CloudCardsController < Api::RecordsController
  self.model = CloudCard
  self.writable_attributes = %i[team_id person_name url position]
end
