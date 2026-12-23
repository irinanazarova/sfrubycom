module Recruiting
  module Jobs
    class FormPreview < ApplicationViewComponentPreview
      # @!group States
      def blank = render_with(job: Job.new, method: :post, submit_label: "Add the job")

      def with_errors = render_with(job: Job.new(status: "live", url: "nowhere").tap(&:validate), method: :post, submit_label: "Add the job")
      # @!endgroup
    end
  end
end
