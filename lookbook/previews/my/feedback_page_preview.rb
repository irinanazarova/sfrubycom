module My
  class FeedbackPagePreview < ApplicationViewComponentPreview
    def default = render_with(title: "Give feedback", hint: "The organizers read every message.")
  end
end
