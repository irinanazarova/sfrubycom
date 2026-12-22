module MailLinksHelper
  def mailto_url(email, body: nil, subject: nil)
    headers = {body:, subject:}.compact_blank.map { |name, value| "#{name}=#{ERB::Util.url_encode(value)}" }

    ["mailto:#{email}", headers.join("&").presence].compact.join("?")
  end
end
