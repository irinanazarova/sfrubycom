require "rails_helper"

describe Job::Trackable do
  let(:job) { build(:job, url: "https://jobs.example.com/roles/1") }

  describe "#apply_url" do
    subject { job.apply_url }

    it { is_expected.to eq("https://jobs.example.com/roles/1?utm_source=sfruby") }

    it "adds the tracking params of the job" do
      job.tracking_query = "?utm_source=community&utm_campaign=winter"

      is_expected.to eq("https://jobs.example.com/roles/1?utm_source=community&utm_campaign=winter")
    end

    it "keeps the query and the fragment of the posting" do
      job.url = "https://jobs.example.com/careers?gh_jid=42#apply"

      is_expected.to eq("https://jobs.example.com/careers?gh_jid=42&utm_source=sfruby#apply")
    end

    it "keeps a param that the posting already has" do
      job.url = "https://jobs.example.com/roles/1?utm_source=partner"

      is_expected.to eq(job.url)
    end

    it "replaces a param of the posting with the one chosen for the job" do
      job.url = "https://jobs.example.com/roles/1?team=a&team=b&utm_source=partner"
      job.tracking_query = "utm_source=community"

      is_expected.to eq("https://jobs.example.com/roles/1?team=a&team=b&utm_source=community")
    end

    it "keeps an address that it cannot parse" do
      job.url = "https://jobs.example.com/roles/a b"

      is_expected.to eq(job.url)
    end
  end

  describe "#tracking_query" do
    it "is a query string" do
      expect(build(:job, tracking_query: "utm_source=sf%20ruby&ref=")).to be_valid
      expect(build(:job, tracking_query: "https://example.com")).to be_invalid
      expect(build(:job, tracking_query: "utm_source=<script>")).to be_invalid
    end

    it "is empty when blank" do
      expect(build(:job, tracking_query: " ").tracking_query).to be_nil
    end
  end
end
