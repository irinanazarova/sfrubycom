# @hidden
class ApplicationViewComponentPreview < ViewComponentContrib::Preview::Base
  self.abstract_class = true

  layout "lookbook/preview_layout"

  private

  def build_user(name: "Alice", email: "alice@example.com", id: nil)
    User.new(name:, email:).tap { it.id = id }
  end

  def build_startup(name: "Bolt.new", **attributes)
    Company.new(slug: name.parameterize, name:, url: "https://#{name.parameterize}.example.com", ruby_product: true,
      description: "AI-native browser tool for building and deploying full-stack web apps with zero code.", **attributes)
  end
end
