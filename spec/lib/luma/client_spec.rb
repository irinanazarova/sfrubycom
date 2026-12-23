require "rails_helper"

describe Luma::Client do
  subject(:client) { described_class.new(api_key: "key", calendar_id: "cal-1") }

  def page(entries, next_cursor: nil)
    Net::HTTPOK.new("1.1", "200", "OK").tap do |response|
      allow(response).to receive(:body).and_return({entries: entries.map { {event: {api_id: it}} }, has_more: !next_cursor.nil?, next_cursor:}.to_json)
    end
  end

  it "reads every page of the calendar with the API key" do
    allow(Net::HTTP).to receive(:get_response) do |uri, headers|
      expect(headers["x-luma-api-key"]).to eq("key")
      uri.query.include?("pagination_cursor=two") ? page(["evt-2"]) : page(["evt-1"], next_cursor: "two")
    end

    expect(client.events.pluck("api_id")).to eq(%w[evt-1 evt-2])
  end

  context "with the guests of an event" do
    before do
      answer = Net::HTTPOK.new("1.1", "200", "OK")
      allow(answer).to receive(:body).and_return({entries:, has_more: false}.to_json)
      allow(Net::HTTP).to receive(:get_response).and_return(answer)
    end

    let(:entries) { [{guest: {user_email: "ada@example.com"}}, {user_email: "grace@example.com"}] }

    it "reads a guest nested under \"guest\" or at the top of the entry" do
      expect(client.guests("evt-1").pluck("user_email")).to eq(%w[ada@example.com grace@example.com])
    end

    it "asks for the approved guests" do
      client.guests("evt-1").to_a

      expect(Net::HTTP).to have_received(:get_response).with(have_attributes(query: "approval_status=approved&event_id=evt-1&pagination_limit=100"), anything)
    end
  end

  it "reads the hosts of an event" do
    answer = Net::HTTPOK.new("1.1", "200", "OK")
    allow(answer).to receive(:body).and_return({hosts: [{email: "linus@example.com"}]}.to_json)
    allow(Net::HTTP).to receive(:get_response).and_return(answer)

    expect(client.hosts("evt-1").pluck("email")).to eq(%w[linus@example.com])
    expect(Net::HTTP).to have_received(:get_response).with(have_attributes(path: "/v1/events/get", query: "event_id=evt-1"), anything)
  end

  it "tells a rate limit from another error" do
    allow(Net::HTTP).to receive(:get_response).and_return(Net::HTTPTooManyRequests.new("1.1", "429", "Too Many Requests"))

    expect { client.events.to_a }.to raise_error(Luma::Client::RateLimited)
  end

  it "stops on an error answer" do
    allow(Net::HTTP).to receive(:get_response).and_return(Net::HTTPUnauthorized.new("1.1", "401", "Unauthorized"))

    expect { client.events.to_a }.to raise_error(Luma::Client::Error, /401/)
  end
end
