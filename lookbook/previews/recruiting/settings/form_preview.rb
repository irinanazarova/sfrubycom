module Recruiting
  module Settings
    class FormPreview < ApplicationViewComponentPreview
      def default = render_with(recruiter: Recruiter.new(id: 1))
    end
  end
end
