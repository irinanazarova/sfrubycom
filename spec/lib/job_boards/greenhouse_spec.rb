require "rails_helper"

describe JobBoards::Greenhouse do
  let(:http) { instance_double(Net::HTTP) }
  let(:answer) { Net::HTTPOK.new("1.1", "200", "OK") }
  let(:jobs) do
    [{id: 5113759008, title: "Senior  Rails Engineer", absolute_url: "https://thatch.com/jobs/senior-rails-engineer-5113759008", company_name: "Thatch",
      location: {name: "Remote - US"}, departments: [{name: "Engineering"}], first_published: "2026-12-01T10:00:00-08:00",
      content: "&lt;p&gt;Ruby on Rails &amp;amp; Postgres&lt;/p&gt;"}]
  end

  before do
    allow(Net::HTTP).to receive(:start).with("boards-api.greenhouse.io", 443, hash_including(use_ssl: true)).and_yield(http)
    allow(http).to receive(:get).with("/v1/boards/thatch/jobs?content=true", anything).and_return(answer)
    allow(answer).to receive(:body).and_return({jobs:}.to_json)
  end

  describe ".postings" do
    it "reads the postings with their text, and links a posting on a careers page through its board" do
      expect(described_class.postings("thatch")).to contain_exactly(have_attributes(
        id: "5113759008", title: "Senior Rails Engineer", url: "https://job-boards.greenhouse.io/thatch/jobs/5113759008",
        company_name: "Thatch", location: "Remote - US", department: "Engineering", published_on: Date.new(2026, 12, 1)
      ))
      expect(described_class.postings("thatch").first.text).to include("Ruby on Rails & Postgres")
    end

    it "is nil when the board does not answer" do
      allow(http).to receive(:get).and_raise(Net::ReadTimeout)

      expect(described_class.postings("thatch")).to be_nil
    end

    it "is nil when the board answers with something else, and skips a posting with no title" do
      allow(answer).to receive(:body).and_return({status: "moved"}.to_json)

      expect(described_class.postings("thatch")).to be_nil

      allow(answer).to receive(:body).and_return({jobs: [jobs.first.merge(id: 1, title: nil), jobs.first.merge(content: nil)]}.to_json)

      expect(described_class.postings("thatch").map(&:id)).to eq(["5113759008"])
    end

    it "is empty when the board is not there" do
      allow(http).to receive(:get).and_return(Net::HTTPNotFound.new("1.1", "404", "Not Found"))

      expect(described_class.postings("thatch")).to eq([])
    end
  end
end
