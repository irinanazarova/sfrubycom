module My
  module Jobs
    class JobRowsPreview < ApplicationViewComponentPreview
      def default
        marked_at = Time.zone.local(2026, 12, 20)
        render_with(marks: [
          JobMark.new(kind: "saved", created_at: marked_at, job: build_job(status: "live")),
          JobMark.new(kind: "saved", created_at: marked_at, job: build_job(title: "Rails Engineer", status: "archived"))
        ])
      end
    end
  end
end
