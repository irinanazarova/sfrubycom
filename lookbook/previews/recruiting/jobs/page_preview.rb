module Recruiting
  module Jobs
    class PagePreview < ApplicationViewComponentPreview
      def default = render_with(title: "Add a job", intro: "It goes on the board at once.")
    end
  end
end
