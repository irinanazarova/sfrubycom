require "rails_helper"

describe JobBoards::Ashby do
  let(:http) { instance_double(Net::HTTP) }
  let(:answer) { Net::HTTPOK.new("1.1", "200", "OK") }
  let(:jobs) do
    [{id: "4f1c", title: "Software Engineer", jobUrl: "https://jobs.ashbyhq.com/whop/4f1c", location: "San Francisco", isRemote: true,
      address: {postalAddress: {addressCountry: "United States"}}, secondaryLocations: [{location: "San Francisco"}, {location: "New York"}],
      department: "Engineering", publishedAt: "2026-11-30T18:00:00.000+00:00", compensation: {compensationTierSummary: "$180K – $240K"},
      descriptionPlain: "Rails and React"},
      {id: "hidden", title: "Unlisted", jobUrl: "https://jobs.ashbyhq.com/whop/hidden", isListed: false}]
  end

  before do
    allow(Net::HTTP).to receive(:start).with("api.ashbyhq.com", 443, hash_including(use_ssl: true)).and_yield(http)
    allow(http).to receive(:get).with("/posting-api/job-board/whop?includeCompensation=true", anything).and_return(answer)
    allow(answer).to receive(:body).and_return({jobs:}.to_json)
  end

  describe ".postings" do
    it "reads the listed postings with every place once and the pay" do
      expect(described_class.postings("whop")).to contain_exactly(have_attributes(
        id: "4f1c", url: "https://jobs.ashbyhq.com/whop/4f1c", location: "San Francisco, Remote, United States, New York",
        pay: "$180K – $240K", text: "Rails and React", published_on: Date.new(2026, 11, 30)
      ))
    end
  end
end
