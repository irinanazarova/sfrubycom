require "rails_helper"

describe JobBoards::Lever do
  let(:http) { instance_double(Net::HTTP) }
  let(:answer) { Net::HTTPOK.new("1.1", "200", "OK") }
  let(:jobs) do
    [{id: "9a8b", text: "Backend Engineer", hostedUrl: "https://jobs.lever.co/angellist/9a8b", workplaceType: "remote",
      categories: {location: "San Francisco", allLocations: ["San Francisco"], team: "Engineering"}, createdAt: 1_764_633_600_000,
      salaryRange: {currency: "USD", min: 150_000, max: 200_000}, descriptionPlain: "Intro",
      lists: [{content: "<li>Ruby on Rails</li>"}], additionalPlain: "Benefits"}]
  end

  before do
    allow(Net::HTTP).to receive(:start).with("api.lever.co", 443, hash_including(use_ssl: true)).and_yield(http)
    allow(http).to receive(:get).with("/v0/postings/angellist?mode=json", anything).and_return(answer)
    allow(answer).to receive(:body).and_return(jobs.to_json)
  end

  describe ".postings" do
    it "reads the postings with the text of their lists" do
      posting = described_class.postings("angellist").sole

      expect(posting).to have_attributes(id: "9a8b", title: "Backend Engineer", location: "San Francisco, Remote", department: "Engineering",
        pay: "USD 150000 - 200000", published_on: Date.new(2025, 12, 1))
      expect(posting.text).to include("Intro", "Ruby on Rails", "Benefits")
    end

    it "is nil when the answer is not a list of postings" do
      allow(answer).to receive(:body).and_return({ok: false}.to_json)

      expect(described_class.postings("angellist")).to be_nil
    end

    it "is empty when the company left the site, and nil when the site fails" do
      allow(http).to receive(:get).and_return(Net::HTTPNotFound.new("1.1", "404", "Not Found"), Net::HTTPBadGateway.new("1.1", "502", "Bad Gateway"))

      expect(Array.new(2) { described_class.postings("angellist") }).to eq([[], nil])
    end
  end
end
