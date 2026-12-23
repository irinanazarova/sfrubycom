module Mailers
  class PostMailerPreview < ApplicationMailerPreview
    def published
      post = Post.new(id: 1, slug: "december-at-sentry", title: "December at Sentry: cheap Ruby, a sunken ship and Poetry", summary: "What we learned at the last meetup of the year.", published_at: Time.zone.local(2026, 12, 20))
      render_email(PostMailer.with(post:, subscription: BlogSubscription.new(id: 1, email: "ada@example.com")).published)
    end
  end
end
