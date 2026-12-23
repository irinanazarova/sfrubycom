module My
  module FeedbackAnswers
    class FormPreview < ApplicationViewComponentPreview
      # @!group States
      def for_an_engineer = render_with(form: FeedbackAnswersForm.new(user: build_user))

      def for_a_recruiter = render_with(form: FeedbackAnswersForm.new(user: User.new(audience: "recruiter")))

      def without_an_answer = render_with(form: FeedbackAnswersForm.new(user: build_user).tap(&:validate))
      # @!endgroup
    end
  end
end
