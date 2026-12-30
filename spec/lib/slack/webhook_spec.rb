require "rails_helper"

describe Slack::Webhook do
  subject(:webhook) { described_class.new(url: "https://hooks.example.com/services/T0/B0/x") }

  let(:http) { instance_double(Net::HTTP) }

  before do
    allow(Net::HTTP).to receive(:start).with("hooks.example.com", 443, hash_including(use_ssl: true)).and_yield(http)
  end

  it "keeps an address it cannot read out of the error, since the address is a secret" do
    expect { described_class.new(url: "https://hooks.example.com/services/SECRET x") }.to raise_error(described_class::Error, "The Slack webhook URL is not valid")
  end

  describe "#post" do
    it "posts the text as JSON, with no link previews" do
      allow(http).to receive(:post).and_return(Net::HTTPOK.new("1.1", "200", "OK"))

      webhook.post("New on the board")

      expect(http).to have_received(:post).with("/services/T0/B0/x",
        {text: "New on the board", unfurl_links: false, unfurl_media: false}.to_json, "Content-Type" => "application/json")
    end

    it "fails on an error answer" do
      forbidden = Net::HTTPForbidden.new("1.1", "403", "Forbidden")
      allow(forbidden).to receive(:body).and_return("invalid_token")
      allow(http).to receive(:post).and_return(forbidden)

      expect { webhook.post("New on the board") }.to raise_error(described_class::Error, /403: invalid_token/)
    end

    it "fails when Slack does not answer" do
      allow(http).to receive(:post).and_raise(Net::OpenTimeout)

      expect { webhook.post("New on the board") }.to raise_error(described_class::Error, /unreachable/)
    end
  end
end
