module Recruiting
  module Candidates
    class StageFormPreview < ApplicationViewComponentPreview
      def default = render_with(candidate: Introduction.new(id: 1, stage: "interviewing"))
    end
  end
end
