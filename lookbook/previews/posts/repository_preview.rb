module Posts
  class RepositoryPreview < ApplicationViewComponentPreview
    self.default_preview_template = "posts/repository_preview/default"

    # @!group States
    def synced = render_with(name: "crmne/ruby_llm", repository: build_repository)

    def not_synced_yet = render_with(name: "ViewComponent/view_component", repository: nil)
    # @!endgroup
  end
end
