module Slack::Mrkdwn
  ESCAPES = {"&" => "&amp;", "<" => "&lt;", ">" => "&gt;"}.freeze
  LINK_SEPARATOR = "|"
  LINK_SEPARATOR_STAND_IN = "/"
  URL_SCHEME = %r{\Ahttps?://}

  module_function

  def escape(text) = text.to_s.gsub(Regexp.union(ESCAPES.keys), ESCAPES)

  def link(url, text = url.sub(URL_SCHEME, "")) = "<#{url}#{LINK_SEPARATOR}#{escape(text).tr(LINK_SEPARATOR, LINK_SEPARATOR_STAND_IN)}>"
end
