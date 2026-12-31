module Shared
  class BenchmarkFiguresPreview < ApplicationViewComponentPreview
    self.default_preview_template = "shared/benchmark_figures_preview/default"

    def default = render_with
  end
end
