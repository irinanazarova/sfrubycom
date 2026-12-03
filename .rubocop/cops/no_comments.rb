module RuboCop
  module Cop
    module SFRuby
      class NoComments < Base
        MSG = "Say it in code: a name, a method, a constant, or a spec. The why goes in the commit message or the docs " \
          "(.claude/skills/self-documenting-code)."

        LOOKBOOK_TAGS = %w[@!group @!endgroup @label @hidden @display @param @logical_path @source @id].freeze
        IMPORTMAP_VERSION_PIN = /\A# @\d/

        def on_new_investigation
          processed_source.comments.reject { directive?(it) }.each { add_offense(it) }
        end

        private

        def directive?(comment)
          shebang?(comment) || magic?(comment) || rubocop_directive?(comment) || lookbook_tag?(comment) ||
            comment.text.match?(IMPORTMAP_VERSION_PIN)
        end

        def shebang?(comment) = comment.loc.line == 1 && comment.text.start_with?("#!")

        def magic?(comment) = MagicComment.parse(comment.text).any?

        def rubocop_directive?(comment) = comment.text.match?(DirectiveComment::DIRECTIVE_COMMENT_REGEXP)

        def lookbook_tag?(comment) = LOOKBOOK_TAGS.include?(comment.text.delete_prefix("#").split.first)
      end
    end
  end
end
