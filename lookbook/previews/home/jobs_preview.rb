module Home
  class JobsPreview < ApplicationViewComponentPreview
    self.default_preview_template = "home/jobs_preview/default"

    # @!group States
    def experienced_and_entry_level = render_with(shortlist: build_shortlist)

    def no_entry_level = render_with(shortlist: Job::Shortlist.new([build_job]))
    # @!endgroup
  end
end
