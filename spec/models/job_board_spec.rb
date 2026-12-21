require "rails_helper"

describe JobBoard do
  describe ".locate" do
    it "finds the board of a posting URL" do
      expect(described_class.locate("https://job-boards.greenhouse.io/Gusto/jobs/123")).to eq(described_class::Location.new(kind: "greenhouse", org: "gusto"))
      expect(described_class.locate("https://jobs.ashbyhq.com/affinity.co/4f1c")).to eq(described_class::Location.new(kind: "ashby", org: "affinity.co"))
      expect(described_class.locate("https://jobs.lever.co/backerkit/9a8b")).to eq(described_class::Location.new(kind: "lever", org: "backerkit"))
    end

    it "finds the board under a careers page on the company's own domain" do
      expect(described_class.locate("https://thatch.com/jobs/backend-5113759008")).to eq(described_class::Location.new(kind: "greenhouse", org: "thatch"))
    end

    it "is nil for a page on another tracking system" do
      expect(described_class.locate("https://apply.workable.com/acme/j/123")).to be_nil
    end
  end

  describe ".track_job_urls" do
    it "adds the board of every job, named after the job's company" do
      gusto = create(:company, name: "Gusto")
      create(:job, :archived, company: gusto, url: "https://job-boards.greenhouse.io/gusto/jobs/1")
      create(:job, url: "https://jobs.example.com/other")

      expect { described_class.track_job_urls }.to change(described_class, :count).by(1)
      expect(described_class.sole).to have_attributes(kind: "greenhouse", org: "gusto", company: gusto)
    end
  end

  describe "#url" do
    it { expect(described_class.new(kind: "ashby", org: "whop").url).to eq("https://jobs.ashbyhq.com/whop") }
  end
end
