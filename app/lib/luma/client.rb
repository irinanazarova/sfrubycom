require "net/http"

class Luma::Client
  Error = Class.new(StandardError)

  LIST_EVENTS_PATH = "/public/v1/calendar/list-events"

  def initialize(api_key:, calendar_id:, api_host: "public-api.luma.com")
    @api_key = api_key
    @calendar_id = calendar_id
    @api_host = api_host
  end

  def events
    Enumerator.new do |yielder|
      cursor = nil
      loop do
        page = get(LIST_EVENTS_PATH, calendar_api_id: calendar_id, pagination_cursor: cursor)
        page.fetch("entries").each { yielder << it.fetch("event") }
        break unless page["has_more"]

        cursor = page.fetch("next_cursor")
      end
    end
  end

  private

  attr_reader :api_key, :calendar_id, :api_host

  def get(path, **params)
    uri = URI::HTTPS.build(host: api_host, path:, query: params.compact.to_query)
    response = Net::HTTP.get_response(uri, {"x-luma-api-key" => api_key, "accept" => "application/json"})
    raise Error, "Luma #{path} answered #{response.code}" unless response.is_a?(Net::HTTPSuccess)

    JSON.parse(response.body)
  end
end
