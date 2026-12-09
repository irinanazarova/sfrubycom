class Api::SponsorTiersController < Api::RecordsController
  self.model = SponsorTier
  self.writable_attributes = %i[conference_id name position job_board organizers logo_size heading_tone shares_row]
end
