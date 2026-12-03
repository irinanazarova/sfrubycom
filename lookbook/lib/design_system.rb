require "herb"
require "lightningcss"
require "prism"

class DesignSystem
  STYLESHEETS = "app/assets/stylesheets"
  TEMPLATES = ["app/views/**/*.html.erb"]
  PRIMITIVE = /\A--(space(-\d+(-5)?)?|text-[\w-]+)\z/
  # Stands for the unknown part of a token name built at render time: var(--avatar-<%= size %>)
  BUILT = "__built__"
  PX_PER_REM = 16

  Group = Data.define(:key, :title, :note, :primitives, :tokens)
  Token = Data.define(:name, :purpose, :value, :step, :used_in)
  TextRole = Data.define(:name, :tokens, :purpose, :used_in, :size, :leading, :weight, :size_wide, :leading_wide)

  def self.format_length(rem)
    return unless rem

    "#{rem.round(4).to_s.delete_suffix(".0")}rem · #{format_px(rem)}"
  end

  def self.format_px(rem) = rem && "#{(rem * PX_PER_REM).round(1).to_s.delete_suffix(".0")}px"

  def self.var_names(node)
    case node
    when Hash
      own = (node["type"] == "var") ? [node.dig("value", "name", "ident")] : []
      own + node.values.flat_map { var_names(it) }
    when Array then node.flat_map { var_names(it) }
    else []
    end
  end

  attr_reader :root

  def initialize(root: Rails.root)
    @root = root
  end

  def metadata = @metadata ||= YAML.load_file(root.join("config/design_system.yml"))

  def groups(page)
    metadata.fetch(page).fetch("groups").map do |key, group|
      Group.new(
        key:, title: group.fetch("title"), note: group["note"], primitives: group["primitives"] == true,
        tokens: group.fetch("tokens").map { |name, purpose| token(name, purpose) }
      )
    end
  end

  def listed_token_names = metadata.keys.flat_map { |page| groups(page).flat_map { it.tokens.map(&:name) } }

  def text_roles
    stylesheet("typography.css").root.every("style").filter_map do |rule|
      name = class_name(rule)
      next unless name&.start_with?("text-")

      role = name.delete_prefix("text-")
      TextRole.new(
        name:, tokens: rule.every("declaration").flat_map { var_names(it.to_h) }.uniq,
        purpose: metadata.dig("typography", "classes", role), used_in: usages.fetch(name, []),
        **%w[size leading weight size-wide leading-wide].to_h { [it.tr("-", "_").to_sym, value("--font-#{role}-#{it}")] }
      )
    end
  end

  # The palette (palette.css, generated from config/palette.yml) is part of the token set
  def token_names = custom_properties("palette.css").keys + custom_properties("tokens.css").keys

  def token(name, purpose = nil)
    nodes = declarations[name]&.dig("value", "value") || []
    step = nodes.first.dig("value", "name", "ident") if nodes.size == 1 && nodes.first["type"] == "var"
    built = usages.select { |pattern, _| pattern.include?(BUILT) && File.fnmatch(pattern.sub(BUILT, "*"), name) }.values.flatten
    used_in = usages.fetch(name, []) + built.map { "#{it} (a built name)" } + referenced_by(name).map { "tokens.css: #{it}" }
    Token.new(name:, purpose:, value: value(name), step:, used_in: used_in.uniq)
  end

  def referenced_by(name)
    @references ||= custom_properties("tokens.css").each_with_object(Hash.new { |hash, key| hash[key] = [] }) do |(token, declaration), result|
      var_names(declaration).uniq.each { result[it] << token }
    end
    @references.fetch(name, [])
  end

  # The value of a token in rem (a length) or a plain number (a weight); nil for colors and other values
  def value(name)
    declaration = declarations[name]
    evaluate(declaration.dig("value", "value")) if declaration
  end

  def primitive_uses
    root.glob("#{STYLESHEETS}/*.css").reject { it.basename.to_s == "tokens.css" }.flat_map do |path|
      var_names(LightningCSS.parse(path.read).root.to_h).grep(PRIMITIVE).map { "#{path.basename}: #{it}" }
    end
  end

  def usages
    @usages ||= sources.each_with_object(Hash.new { |hash, key| hash[key] = [] }) do |(source, names), result|
      names.each { result[it] << source unless result[it].include?(source) }
    end
  end

  def templates = TEMPLATES.flat_map { root.glob(it) }.sort

  private

  def sources
    stylesheets = root.glob("#{STYLESHEETS}/*.css").reject { it.basename.to_s == "tokens.css" }.map do |path|
      [path.basename.to_s, var_names(LightningCSS.parse(path.read).root.to_h)]
    end

    stylesheets + templates.map do |path|
      template = Template.new(path.read)
      [path.relative_path_from(root.join("app/views")).to_s.delete_suffix(".html.erb"), template.var_names + template.class_names]
    end
  end

  def stylesheet(name) = LightningCSS.parse(root.join(STYLESHEETS, name).read)

  def declarations = @declarations ||= custom_properties("palette.css").merge(custom_properties("theme.css"), custom_properties("tokens.css"))

  def evaluate(nodes)
    nodes = nodes.reject { it["type"] == "token" && it.dig("value", "type") == "white-space" }
    return evaluate_node(nodes.first) if nodes.size == 1
    return unless nodes.size == 3 && nodes[1]["type"] == "token" && nodes[1].dig("value", "type") == "delim"

    left, right = evaluate_node(nodes[0]), evaluate_node(nodes[2])
    return unless left && right

    (nodes[1].dig("value", "value") == "*") ? left * right : left / right
  end

  def evaluate_node(node)
    case node["type"]
    when "length"
      length = node["value"]
      {"rem" => length["value"], "px" => length["value"] / PX_PER_REM}[length["unit"]]
    when "var" then value(node.dig("value", "name", "ident"))
    when "function" then evaluate(node.dig("value", "arguments")) if node.dig("value", "name") == "calc"
    when "token" then node.dig("value", "value") if node.dig("value", "type") == "number"
    end
  end

  def custom_properties(name)
    stylesheet(name).root.every("declaration").map(&:to_h).select { it["property"] == "custom" }.to_h do
      [it.dig("value", "name"), it]
    end
  end

  def class_name(rule)
    selectors = rule.to_h.dig("value", "selectors")
    return unless selectors&.size == 1 && selectors.first.size == 1

    component = selectors.first.first
    component["name"] if component["type"] == "class"
  end

  def var_names(node) = self.class.var_names(node)

  # A template: the custom properties it reads and sets, and the classes it uses. An ERB tag in a
  # `style` attribute becomes each string literal of its code (`"icon" : "inline"`), or BUILT when it has none
  class Template < Herb::Visitor
    MAX_VARIANTS = 16

    def initialize(source)
      @var_names = []
      @class_names = []
      @defined = []
      Herb.parse(source).value.accept(self)
    end

    attr_reader :class_names, :defined

    def var_names = @var_names.uniq

    def visit_html_element_node(node)
      if node.tag_name&.value == "style" && node.open_tag.children.any? { attribute_name(it) == "scoped" }
        read_css(node.body.map { it.content }.join)
      end
      super
    end

    def visit_html_attribute_node(node)
      case attribute_name(node)
      when "class" then @class_names.concat(variants(node, " ").first.split)
      when "style" then variants(node, BUILT).each { read_css(".style { #{it} }") }
      end
      super
    end

    def visit_erb_content_node(node)
      read_ruby(node.content.value)
      super
    end

    def visit_erb_block_node(node)
      read_ruby(node.content.value)
      super
    end

    private

    def read_css(css)
      tree = LightningCSS.parse(css, error_recovery: true).root
      @var_names.concat(DesignSystem.var_names(tree.to_h))
      @defined.concat(tree.every("declaration").map(&:to_h).select { it["property"] == "custom" }.map { it.dig("value", "name") })
    end

    def read_ruby(code)
      ruby = RubyCode.new
      Prism.parse(code).value.accept(ruby)
      @class_names.concat(ruby.class_names)
      ruby.strings.select { it.include?("var(") }.each { read_css(".style { --value: #{it} }") }
    end

    def attribute_name(node)
      return unless node.is_a?(Herb::AST::HTMLAttributeNode)

      node.name.children.map { it.content }.join
    end

    def variants(node, unknown)
      (node.value&.children || []).reduce([""]) do |texts, child|
        options = child.is_a?(Herb::AST::LiteralNode) ? [child.content] : erb_strings(child, unknown)
        texts.product(options).map(&:join).first(MAX_VARIANTS)
      end
    end

    def erb_strings(node, unknown)
      return [unknown] unless node.respond_to?(:content) && node.content.respond_to?(:value)

      ruby = RubyCode.new
      Prism.parse(node.content.value).value.accept(ruby)
      ruby.strings.presence || [unknown]
    end
  end

  class RubyCode < Prism::Visitor
    attr_reader :class_names, :strings

    def initialize
      @class_names = []
      @strings = []
    end

    def visit_assoc_node(node)
      if node.key.is_a?(Prism::SymbolNode) && node.key.unescaped == "class" && node.value.is_a?(Prism::StringNode)
        @class_names.concat(node.value.unescaped.split)
      end
      super
    end

    def visit_string_node(node)
      @strings << node.unescaped
      super
    end
  end
end
