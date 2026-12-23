module My
  module Feedbacks
    class FormPreview < ApplicationViewComponentPreview
      # @!group States
      def blank = render_with(feedback: Feedback.new(kind: "problem"))

      def with_error = render_with(feedback: Feedback.new(kind: "idea", audience: "engineer", message: "").tap(&:validate))
      # @!endgroup
    end
  end
end
