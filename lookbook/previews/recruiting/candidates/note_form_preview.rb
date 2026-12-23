module Recruiting
  module Candidates
    class NoteFormPreview < ApplicationViewComponentPreview
      def default = render_with(candidate: Introduction.new(id: 1, company_note: "Call on Monday"))
    end
  end
end
