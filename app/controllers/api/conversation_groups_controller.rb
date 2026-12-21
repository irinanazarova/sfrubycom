class Api::ConversationGroupsController < Api::RecordsController
  self.model = ConversationGroup
  self.writable_attributes = %i[schedule_block_id audience title]
end
