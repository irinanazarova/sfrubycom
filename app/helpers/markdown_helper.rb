module MarkdownHelper
  def markdown_url(path, **query) = [canonical_url(SitePage.markdown_path(path)), query.to_query.presence].compact.join("?")

  def markdown_link(text, url) = url ? "[#{text}](#{url})" : text
end
