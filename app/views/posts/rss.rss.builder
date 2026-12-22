xml.instruct! :xml, version: "1.0", encoding: "UTF-8"
xml.rss :version => "2.0", "xmlns:atom" => "http://www.w3.org/2005/Atom", "xmlns:content" => "http://purl.org/rss/1.0/modules/content/", "xmlns:dc" => "http://purl.org/dc/elements/1.1/" do
  xml.channel do
    xml.title t("posts.feed.title")
    xml.link canonical_url(posts_path)
    xml.tag! "atom:link", href: canonical_url(blog_rss_path), rel: "self", type: "application/rss+xml"
    xml.description t("posts.feed.description")
    xml.language "en-us"

    @posts.each do |post|
      xml.item do
        xml.title post.title
        xml.link canonical_url(post_path(post))
        xml.guid canonical_url(post_path(post)), isPermaLink: "true"
        xml.pubDate post.published_at.httpdate
        xml.tag! "dc:creator", post.author.name
        xml.description post.summary
        xml.tag!("content:encoded") { xml.cdata! post.document.to_html(base_url: canonical_url("/")) }
      end
    end
  end
end
