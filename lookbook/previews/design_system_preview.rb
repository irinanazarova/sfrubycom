# The design system for designers and developers: each token with its purpose, value, and usage.
# The pages and their groups come from config/design_system.yml.
# @label Design System
class DesignSystemPreview < ApplicationViewComponentPreview
  def typography
    groups = design_system.groups("typography").map do |group|
      group.with(tokens: group.tokens.reject { it.name.end_with?("-leading") })
    end

    render_with(roles: design_system.text_roles, groups:, leadings: design_system.token_names.grep(/-leading\z/).index_with { design_system.value(it) })
  end

  def spacing = render_with(groups: design_system.groups("spacing"))

  def colors = render_with(groups: design_system.groups("colors"))

  def sizes = render_with(groups: design_system.groups("sizes"))

  def radius = render_with(groups: design_system.groups("radius"))

  def layout = render_with(groups: design_system.groups("layout"))

  def effects = render_with(groups: design_system.groups("effects"))

  private

  def design_system = @design_system ||= DesignSystem.new
end
