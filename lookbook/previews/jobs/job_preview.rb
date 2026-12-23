module Jobs
  class JobPreview < ApplicationViewComponentPreview
    self.default_preview_template = "jobs/job_preview/default"

    # @!group States
    def sponsor_promoted = render_with(job: build_job, promoted: true)

    def marked_by_the_person = render_with(job: build_job.tap { it.id = 1 }, promoted: false, marks: [JobMark.new(id: 1, kind: "applied")])

    def introduction_requested = render_with(job: build_job.tap { it.id = 1 }, promoted: false, marks: [], introduction: Introduction.new(id: 1))

    def entry_level = render_with(job: build_job(title: "Software Engineer Internship (Summer 2027)", entry_level: true, salary: "$58.65/hr undergraduate, $64.42/hr graduate",
      chips: ["Fullstack", "GraphQL", "React", "Mentorship"]), promoted: false)

    def entry_level_at_a_sponsor = render_with(job: build_job(title: "Software Engineer, New Grad", entry_level: true), promoted: true)

    def yc_backed_without_logo_or_salary
      company = Company.new(name: "Koah Labs", yc: true, industry: "AI / Dev Tools", growth_stage: "seed")
      render_with(job: build_job(title: "Founding Engineer", company:, location: "San Francisco, CA", salary: nil, chips: ["Fullstack", "AI-native", "Founding role"]),
        promoted: false)
    end
    # @!endgroup
  end
end
