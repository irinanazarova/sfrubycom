require "rails_helper"

describe Luma::Client do
  subject(:client) { described_class.new(api_key: "key", calendar_id: "cal-1") }

  def page(entries, next_cursor: nil)
    instance_double(Net::HTTPOK, code: "200", is_a?: true, body: {entries: entries.map { {event: {api_id: it}} }, has_more: !next_cursor.nil?, next_cursor:}.to_json)
  end

  it "reads every page of the calendar with the API key" do
    allow(Net::HTTP).to receive(:get_response) do |uri, headers|
      expect(headers["x-luma-api-key"]).to eq("key")
      uri.query.include?("pagination_cursor=two") ? page(["evt-2"]) : page(["evt-1"], next_cursor: "two")
    end

    expect(client.events.pluck("api_id")).to eq(%w[evt-1 evt-2])
  end

  it "reads the approved guests of an event" do
    answer = instance_double(Net::HTTPOK, code: "200", is_a?: true, body: {entries: [{guest: {user_email: "ada@example.com"}}, {user_email: "grace@example.com"}], has_more: false}.to_json)
    allow(Net::HTTP).to receive(:get_response).and_return(answer)

    expect(client.guests("evt-1").pluck("user_email")).to eq(%w[ada@example.com grace@example.com])
    expect(Net::HTTP).to have_received(:get_response).with(have_attributes(query: "approval_status=approved&event_id=evt-1&pagination_limit=100"), anything)
  end

  it "tells a rate limit from another error" do
    allow(Net::HTTP).to receive(:get_response).and_return(instance_double(Net::HTTPTooManyRequests, is_a?: false, code: "429"))

    expect { client.events.to_a }.to raise_error(Luma::Client::RateLimited)
  end

  it "stops on an error answer" do
    allow(Net::HTTP).to receive(:get_response).and_return(instance_double(Net::HTTPUnauthorized, is_a?: false, code: "401"))

    expect { client.events.to_a }.to raise_error(Luma::Client::Error, /401/)
  end
end
