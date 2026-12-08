module News
  class ItemPreview < ApplicationViewComponentPreview
    self.default_preview_template = "news/item_preview/default"

    # @!group States
    def funding = render_with(item: build_news_item)

    def with_reactions
      item = build_news_item(headline: "Ruby 4.0 ships with ZJIT on by default", category: "product", source: "ruby-lang.org",
        summary: "Ruby 4.0 turns ZJIT on by default. Rails apps boot 30% faster in the benchmarks.")
      item.reactions.build(author: "Dennis Paagman", title: "How fast can you actually patch Ruby?", url: "https://paagman.dev/how-fast-can-you-patch-ruby/")
      item.reactions.build(author: "Ada Lovelace", title: "ZJIT in production", url: "https://ada.example.com/zjit")
      render_with(item:)
    end

    def long_headline = render_with(item: build_news_item(
      headline: "Shopify Q3: revenue up 32% to $3.74B, GMV up 29% to $119B, and free cash flow reaches a 22% margin on the quarter"
    ))
    # @!endgroup
  end
end
