module My
  module IntroductionOutcomes
    class FormPreview < ApplicationViewComponentPreview
      def default = render_with(introduction: Introduction.new(id: 1, status: "passed_on", job_title: "Staff Software Engineer"))
    end
  end
end
