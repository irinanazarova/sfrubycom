module Home
  class NewestJobsPreview < ApplicationViewComponentPreview
    self.default_preview_template = "home/newest_jobs_preview/default"

    # @!group States
    def newest_and_entry_level = render_with(shortlist: build_shortlist)

    def no_entry_level = render_with(shortlist: Job::Shortlist.new([build_job.tap { it.id = 1 }]))
    # @!endgroup

    private

    def render_with(**locals) = super(roles_count: 130, **locals)
  end
end
