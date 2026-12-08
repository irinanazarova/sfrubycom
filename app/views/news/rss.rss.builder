xml.instruct! :xml, version: "1.0", encoding: "UTF-8"
published_at = ->(item) { item.published_on.in_time_zone("UTC").noon }
I18n.with_locale(:en) do
  xml.rss :version => "2.0", "xmlns:atom" => "http://www.w3.org/2005/Atom" do
    xml.channel do
      xml.title t("news.feed.title")
      xml.link news_index_url
      xml.tag! "atom:link", href: news_rss_url, rel: "self", type: "application/rss+xml"
      xml.description t("news.feed.description")
      xml.language "en-us"
      xml.lastBuildDate((@items.first&.then(&published_at) || Time.current).httpdate)

      @items.each do |item|
        xml.item do
          xml.title item.headline
          xml.link item.url
          xml.guid "sfruby-news-#{item.slug}", isPermaLink: "false"
          xml.pubDate published_at.call(item).httpdate
          xml.category t("news.categories.#{item.category}")
          xml.description item.source ? "#{item.summary} (via #{item.source})" : item.summary
        end
      end
    end
  end
end
