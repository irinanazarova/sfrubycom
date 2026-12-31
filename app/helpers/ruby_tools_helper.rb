module RubyToolsHelper
  def ruby_tool_link(name, text = name) = {link: text, href: RubyTools.url(name)}

  def ruby_tool_markdown(name, text = name) = "[#{text}](#{RubyTools.url(name)})"
end
