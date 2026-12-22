module Jobs
  class OpenRolesPreview < ApplicationViewComponentPreview
    self.default_preview_template = "jobs/open_roles_preview/default"

    # @!group States
    def one_role = render_with(jobs: build_open_roles(build_startup, ["Senior Rails Engineer"]).listed_jobs)

    def several_roles = render_with(jobs: build_open_roles(build_startup, ["Senior Rails Engineer", "Software Engineer, New Grad",
      "Staff Software Engineer, Payroll Platform and Developer Experience Infrastructure"]).listed_jobs)
    # @!endgroup
  end
end
