class Api::ScheduleBlocksController < Api::RecordsController
  self.model = ScheduleBlock
  self.writable_attributes = %i[conference_id kind starts_at ends_at audience track title host_name location description url]
end
