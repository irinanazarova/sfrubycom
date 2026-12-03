# @hidden
class ApplicationViewComponentPreview < ViewComponentContrib::Preview::Base
  self.abstract_class = true

  layout "lookbook/preview_layout"

  private

  def build_user(name: "Alice", email: "alice@example.com", id: nil)
    User.new(name:, email:).tap { it.id = id }
  end
end
