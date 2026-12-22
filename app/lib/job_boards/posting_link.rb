require "net/http"

class JobBoards::PostingLink
  MAX_REDIRECTS = 3
  WORKABLE_PAGE = %r{\Ahttps://apply\.workable\.com/(?<org>[^/]+)/j/(?<id>[^/?#]+).*\z}

  def initialize(url)
    @url = url.sub(WORKABLE_PAGE, 'https://apply.workable.com/api/v2/accounts/\k<org>/jobs/\k<id>')
  end

  def status
    uri = URI(url)
    redirects_left = MAX_REDIRECTS
    while (response = get(uri)).is_a?(Net::HTTPRedirection) && redirects_left.positive?
      uri = URI.join(uri, response["location"].to_s)
      return :unknown unless leads_to_posting?(uri)

      redirects_left -= 1
    end
    status_of(response)
  rescue *JobBoards::Reader::TRANSPORT_ERRORS, URI::InvalidURIError
    :unknown
  end

  private

  attr_reader :url

  def status_of(response)
    case response
    when Net::HTTPSuccess then :open
    when *JobBoards::Reader::GONE then :closed
    else :unknown
    end
  end

  def leads_to_posting?(uri) = uri.is_a?(URI::HTTP) && uri.path.include?(File.basename(URI(url).path))

  def get(uri)
    timeout = JobBoards::Reader::TIMEOUT_SECONDS
    Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https", open_timeout: timeout, read_timeout: timeout) { it.get(uri.request_uri) }
  end
end
