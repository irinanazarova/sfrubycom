module Recruiting
  module Candidates
    class ListPreview < ApplicationViewComponentPreview
      def default
        candidate = Introduction.new(id: 1, user: build_profile.user, job_title: "Staff Software Engineer", passed_on_at: Time.zone.local(2026, 12, 20))
        render_with(candidates: [candidate])
      end
    end
  end
end
