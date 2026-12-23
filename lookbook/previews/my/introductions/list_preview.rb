module My
  module Introductions
    class ListPreview < ApplicationViewComponentPreview
      def default
        introductions = [["requested", nil], ["passed_on", nil], ["passed_on", "interviewed"], ["declined", nil]].map.with_index(1) do |(status, reported_outcome), id|
          Introduction.new(id:, status:, reported_outcome:, company: Company.new(name: "Gusto"), job_title: "Staff Software Engineer")
        end
        render_with(introductions:)
      end
    end
  end
end
