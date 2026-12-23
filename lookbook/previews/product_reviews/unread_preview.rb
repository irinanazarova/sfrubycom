module ProductReviews
  class UnreadPreview < ApplicationViewComponentPreview
    # @!group States
    def none = render_with(feedbacks: [])

    def some
      created_at = Time.zone.local(2026, 12, 20)
      render_with(feedbacks: [
        Feedback.new(id: 1, user: build_user, audience: "engineer", kind: "idea", message: "Show the team size.\nAnd the time zone.", page: "/jobs", created_at:),
        Feedback.new(id: 2, audience: "recruiter", kind: "answer", question: "missing", message: "A weekly digest", created_at:)
      ])
    end
    # @!endgroup
  end
end
