module Recruiting
  module Jobs
    class ListPreview < ApplicationViewComponentPreview
      def default = render_with(jobs: [build_job(slug: "staff-gusto"), build_job(title: "Rails Engineer", slug: "rails-gusto", gone_from_board_at: Time.zone.local(2026, 12, 20))])
    end
  end
end
