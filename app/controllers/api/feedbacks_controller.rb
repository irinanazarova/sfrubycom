class Api::FeedbacksController < Api::RecordsController
  self.model = Feedback
  self.writable_attributes = %i[theme_id]
  self.hidden_attributes = %i[user_id]
end
