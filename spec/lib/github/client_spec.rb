require "rails_helper"

describe Github::Client do
  subject(:client) { described_class.new(token: "reader-token") }

  let(:http) { instance_double(Net::HTTP) }

  before do
    allow(Net::HTTP).to receive(:start).with("api.github.com", hash_including(use_ssl: true)).and_yield(http)
  end

  describe "#star" do
    it "stars the repository as the reader" do
      allow(http).to receive(:request).and_return(Net::HTTPNoContent.new("1.1", "204", "No Content"))

      client.star("crmne/ruby_llm")

      expect(http).to have_received(:request).with(have_attributes(method: "PUT", path: "/user/starred/crmne/ruby_llm")) do |request|
        expect(request["Authorization"]).to eq("Bearer reader-token")
      end
    end

    it "tells a refused token from other errors" do
      allow(http).to receive(:request).and_return(Net::HTTPUnauthorized.new("1.1", "401", "Unauthorized"))
      expect { client.star("crmne/ruby_llm") }.to raise_error(described_class::Unauthorized)

      allow(http).to receive(:request).and_return(Net::HTTPForbidden.new("1.1", "403", "Forbidden"))
      expect { client.star("crmne/ruby_llm") }.to raise_error(described_class::Error, /403/)
    end

    it "follows a renamed repository, on the API host only" do
      moved = Net::HTTPTemporaryRedirect.new("1.1", "307", "Temporary Redirect")
      moved["Location"] = "https://api.github.com/user/starred/new/name"
      allow(http).to receive(:request).and_return(moved, Net::HTTPNoContent.new("1.1", "204", "No Content"))
      client.star("old/name")
      expect(http).to have_received(:request).with(have_attributes(method: "PUT", path: "/user/starred/new/name"))

      moved["Location"] = "https://example.com/steal"
      allow(http).to receive(:request).and_return(moved)
      expect { client.star("old/name") }.to raise_error(described_class::Error, /another host/)
    end

    it "names the rate limit" do
      limited = Net::HTTPForbidden.new("1.1", "403", "Forbidden")
      limited["x-ratelimit-remaining"] = "0"
      allow(http).to receive(:request).and_return(limited)

      expect { client.star("crmne/ruby_llm") }.to raise_error(described_class::RateLimited)
    end

    it "fails when GitHub does not answer" do
      allow(http).to receive(:request).and_raise(Net::ReadTimeout)

      expect { client.star("crmne/ruby_llm") }.to raise_error(described_class::Error, /unreachable/)
    end
  end
end
