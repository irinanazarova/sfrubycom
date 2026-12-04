require "rails_helper"

describe Luma::Client do
  subject(:client) { described_class.new(api_key: "key", calendar_id: "cal-1") }

  def page(entries, next_cursor: nil)
    instance_double(Net::HTTPOK, is_a?: true, body: {entries: entries.map { {event: {api_id: it}} }, has_more: !next_cursor.nil?, next_cursor:}.to_json)
  end

  it "reads every page of the calendar with the API key" do
    allow(Net::HTTP).to receive(:get_response) do |uri, headers|
      expect(headers["x-luma-api-key"]).to eq("key")
      uri.query.include?("pagination_cursor=two") ? page(["evt-2"]) : page(["evt-1"], next_cursor: "two")
    end

    expect(client.events.pluck("api_id")).to eq(%w[evt-1 evt-2])
  end

  it "stops on an error answer" do
    allow(Net::HTTP).to receive(:get_response).and_return(instance_double(Net::HTTPUnauthorized, is_a?: false, code: "401"))

    expect { client.events.to_a }.to raise_error(Luma::Client::Error, /401/)
  end
end
