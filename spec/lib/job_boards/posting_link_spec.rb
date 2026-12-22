require "rails_helper"

describe JobBoards::PostingLink do
  let(:http) { instance_double(Net::HTTP) }
  let(:ok) { Net::HTTPOK.new("1.1", "200", "OK") }
  let(:not_found) { Net::HTTPNotFound.new("1.1", "404", "Not Found") }

  before { allow(Net::HTTP).to receive(:start).and_yield(http) }

  describe "#status" do
    it "is open for a page that answers and closed for one that is gone" do
      allow(http).to receive(:get).and_return(ok, not_found, Net::HTTPGone.new("1.1", "410", "Gone"))

      expect(Array.new(3) { described_class.new("https://acme.example.com/jobs/1").status }).to eq(%i[open closed closed])
    end

    it "follows a redirect to its page" do
      moved = Net::HTTPMovedPermanently.new("1.1", "301", "Moved").tap { it["location"] = "/jobs/1/" }
      allow(http).to receive(:get).with("/jobs/1").and_return(moved)
      allow(http).to receive(:get).with("/jobs/1/").and_return(not_found)

      expect(described_class.new("https://acme.example.com/jobs/1").status).to eq(:closed)
    end

    it "is unknown when a redirect leaves the posting for another page" do
      moved = Net::HTTPFound.new("1.1", "302", "Found").tap { it["location"] = "https://acme.example.com/careers" }
      allow(http).to receive(:get).and_return(moved, ok)

      expect(described_class.new("https://acme.example.com/jobs/1").status).to eq(:unknown)
    end

    it "is unknown when the site refuses, fails or redirects without an end" do
      endless = Net::HTTPFound.new("1.1", "302", "Found").tap { it["location"] = "/jobs/1" }
      allow(http).to receive(:get).and_return(Net::HTTPForbidden.new("1.1", "403", "Forbidden"), endless)

      expect(Array.new(2) { described_class.new("https://acme.example.com/jobs/1").status }).to eq(%i[unknown unknown])

      allow(Net::HTTP).to receive(:start).and_raise(Net::OpenTimeout)
      expect(described_class.new("https://acme.example.com/jobs/1").status).to eq(:unknown)
    end

    it "asks the Workable API, because its pages answer for a closed role too" do
      allow(http).to receive(:get).with("/api/v2/accounts/crewai/jobs/8399D12DB8").and_return(not_found)

      expect(described_class.new("https://apply.workable.com/crewai/j/8399D12DB8/").status).to eq(:closed)
    end
  end
end
