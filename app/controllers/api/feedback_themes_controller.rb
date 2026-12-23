class Api::FeedbackThemesController < Api::RecordsController
  self.model = FeedbackTheme
  self.writable_attributes = %i[title]
end
