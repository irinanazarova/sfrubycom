module Jobs
  class PostingRulesPreview < ApplicationViewComponentPreview
    self.default_preview_template = "jobs/posting_rules_preview/default"

    def default = render_with
  end
end
