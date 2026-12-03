module HerbExt
  class RegionVisitor < Herb::Visitor
    OCCURRENCES = Herb::Engine::Slots::Visitor::OCCURRENCES
    OUTER = "__herb_outer_region_occurrences"

    required_parser_option herb_directives: true

    def visit_document_node(node)
      @key = node.children.find { region_directive?(it) }&.argument.presence
      super
    end

    def finish(node)
      return unless @key

      node.children.unshift(erb_code("#{OUTER} = #{OCCURRENCES}; #{OCCURRENCES} = ::HerbExt::Regions.occurrences(@virtual_path, #{@key})"))
      node.children.push(erb_code("#{OCCURRENCES} = #{OUTER}"))
    end

    def inspect = "#<#{self.class.name}>"

    private

    def region_directive?(node) = node.is_a?(Herb::AST::HerbDirectiveNode) && node.directive == "region"

    def erb_code(code)
      Herb::AST::ERBContentNode.build(
        tag_opening: token(:erb_start, "<%"),
        content: token(:erb_content, " #{code} "),
        tag_closing: token(:erb_end, "%>"),
        valid: true
      )
    end

    def token(type, value) = Herb::Token.new(value.dup, Herb::Range.zero, Herb::Location.zero, type.to_s)
  end
end
