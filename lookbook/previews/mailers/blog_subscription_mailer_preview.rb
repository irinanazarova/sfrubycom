module Mailers
  class BlogSubscriptionMailerPreview < ApplicationMailerPreview
    def confirmation = render_email(BlogSubscriptionMailer.with(email: "ada@example.com").confirmation)
  end
end
