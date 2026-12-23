module Recruiting
  module Jobs
    class FormPreview < ApplicationViewComponentPreview
      # @!group States
      def blank = render_with(job: Job.new)

      def with_errors = render_with(job: Job.new(status: "live", url: "nowhere").tap(&:validate))
      # @!endgroup
    end
  end
end
