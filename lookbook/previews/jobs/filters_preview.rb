module Jobs
  class FiltersPreview < ApplicationViewComponentPreview
    self.default_preview_template = "jobs/filters_preview/default"

    # @!group States
    def nothing_chosen = render_with(board: board)

    def remote_entry_level = render_with(board: board("worktype" => "remote", "level" => "entry"))
    # @!endgroup

    private

    def board(filters = {})
      fintech = Company.new(name: "Chime", industry: "Fintech", growth_stage: "large")
      saas = Company.new(name: "Hudu", industry: "Enterprise SaaS", growth_stage: "early")
      jobs = [
        build_job(company: fintech, location: "Remote (US)"),
        build_job(company: fintech, title: "Software Engineer, New Grad", location: "Remote (US)", salary: "$120K - $140K"),
        build_job(company: saas, title: "Senior Rails Engineer", location: "Oakland, CA"),
        build_job(company: saas, title: "Engineering Manager", location: "Los Angeles, CA (Hybrid)", salary: nil)
      ]
      Job::Board.new(jobs, filters:, featured_company_ids: [])
    end
  end
end
