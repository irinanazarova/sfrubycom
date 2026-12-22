class Api::ScheduleBlockSlotsController < Api::RecordsController
  self.model = ScheduleBlock::Slot
  self.writable_attributes = %i[schedule_block_id talk_id starts_at position]
end
