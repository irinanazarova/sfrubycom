module JobMarks
  class MarksPreview < ApplicationViewComponentPreview
    # @!group States
    def none = render_with(job: build_job.tap { it.id = 1 }, marks: [])

    def saved_and_applied = render_with(job: build_job.tap { it.id = 2 }, marks: [JobMark.new(id: 1, kind: "saved"), JobMark.new(id: 2, kind: "applied")])
    # @!endgroup
  end
end
