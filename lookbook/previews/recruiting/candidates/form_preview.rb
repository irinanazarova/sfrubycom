module Recruiting
  module Candidates
    class FormPreview < ApplicationViewComponentPreview
      def default = render_with(candidate: Introduction.new(id: 1, stage: "interviewing", company_note: "Call on Monday"))
    end
  end
end
