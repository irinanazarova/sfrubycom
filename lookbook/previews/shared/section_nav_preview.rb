module Shared
  class SectionNavPreview < ApplicationViewComponentPreview
    def default = render_with(label: "Your account", links: [["Profile", "/my/profile"], ["Jobs", "/my/jobs"]])
  end
end
