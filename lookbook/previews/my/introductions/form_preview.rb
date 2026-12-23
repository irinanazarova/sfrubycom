module My
  module Introductions
    class FormPreview < ApplicationViewComponentPreview
      # @!group States
      def blank = render_with(introduction: Introduction.new(job: build_job), addresses: ["ada@example.com", "ada@work.example"])

      def with_errors = render_with(introduction: Introduction.new(user: build_user, job: build_job).tap(&:validate), addresses: ["ada@example.com"])
      # @!endgroup
    end
  end
end
