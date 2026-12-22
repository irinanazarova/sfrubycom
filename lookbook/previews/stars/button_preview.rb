module Stars
  class ButtonPreview < ApplicationViewComponentPreview
    self.default_preview_template = "stars/button_preview/default"

    # @!group States
    def card_button = render_with(repository: build_repository, compact: false)

    def beside_a_link = render_with(repository: build_repository, compact: true)
    # @!endgroup
  end
end
