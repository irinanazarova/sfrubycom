require "net/http"

class Luma::Client
  Error = Class.new(StandardError)
  RateLimited = Class.new(Error)

  LIST_EVENTS_PATH = "/public/v1/calendar/list-events"
  GET_EVENT_PATH = "/v1/events/get"
  LIST_GUESTS_PATH = "/v1/events/guests/list"
  GUESTS_PER_PAGE = 100

  def initialize(api_key:, calendar_id:, api_host: "public-api.luma.com")
    @api_key = api_key
    @calendar_id = calendar_id
    @api_host = api_host
  end

  def events = entries(LIST_EVENTS_PATH, calendar_api_id: calendar_id) { it&.dig("event") }

  def guests(event_id)
    entries(LIST_GUESTS_PATH, event_id:, approval_status: "approved", pagination_limit: GUESTS_PER_PAGE) { it["guest"] || it }
  end

  def hosts(event_id) = get(GET_EVENT_PATH, event_id:).fetch("hosts")

  private

  attr_reader :api_key, :calendar_id, :api_host

  def entries(path, **params, &reader)
    Enumerator.new do |yielder|
      cursor = nil
      loop do
        page = get(path, **params, pagination_cursor: cursor)
        page.fetch("entries").map(&reader).each { yielder << it }
        break unless page["has_more"]

        cursor = page.fetch("next_cursor")
      end
    end
  end

  def get(path, **params)
    uri = URI::HTTPS.build(host: api_host, path:, query: params.compact.to_query)
    response = Net::HTTP.get_response(uri, {"x-luma-api-key" => api_key, "accept" => "application/json"})
    raise RateLimited, "Luma #{path} answered 429" if response.is_a?(Net::HTTPTooManyRequests)
    raise Error, "Luma #{path} answered #{response.code}" unless response.is_a?(Net::HTTPSuccess)

    JSON.parse(response.body)
  end
end
