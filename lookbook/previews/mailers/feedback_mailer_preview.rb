module Mailers
  class FeedbackMailerPreview < ApplicationMailerPreview
    def request_answers = render_email(FeedbackMailer.with(user: build_user).request_answers)
  end
end
