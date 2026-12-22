xml.instruct!
xml.urlset xmlns: "http://www.sitemaps.org/schemas/sitemap/0.9" do
  @pages.each do |page|
    xml.url { xml.loc canonical_url(page.path) }
  end
  @posts.each do |post|
    xml.url do
      xml.loc canonical_url(post_path(post))
      xml.lastmod post.updated_at.iso8601
    end
  end
end
