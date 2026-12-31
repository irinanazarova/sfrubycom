module Home
  class WhyRubyPreview < ApplicationViewComponentPreview
    self.default_preview_template = "home/why_ruby_preview/default"

    # @!group States
    def with_the_opening_address = render_with(video: build_opening_address)

    def without_the_video = render_with(video: nil)
    # @!endgroup

    private

    def render_with(**locals) = super(report: BenchmarkReport.ruby_vs_python, **locals)
  end
end
