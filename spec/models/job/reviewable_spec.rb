require "rails_helper"

describe Job::Reviewable do
  let_it_be(:company) { create(:company) }
  let_it_be(:job) { create(:job, :proposed_by_scan, company:, location: "SF, Remote, United States", salary: "USD 180000 - 220000") }

  let(:posting) { JobBoards::Posting.new(id: job.board_posting_id, title: job.title, url: job.url, location: "SF, Remote, United States", pay: "USD 180000 - 220000", text: "Rails") }
  let(:decision) { "approve" }
  let(:suggestion) do
    Job::Suggestion.new(decision:, reason: "Series A", location: "Remote (US)", salary: "$180K - $220K", employment_type: "Full-time",
      description: "Acme builds payroll on Rails.", chips: ["Backend"], entry_level: true)
  end

  describe ".awaiting_review" do
    it "lists the jobs that the scan proposed and no review decided, but not a job that an agent proposed" do
      create(:job, :pending_review, company:)
      create(:job, :proposed_by_scan, company:, status: "live", description: "Rails", employment_type: "Full-time")
      create(:job, :proposed_by_scan, company:, suggested_decision: "hold", suggested_reason: "Series D")

      expect(Job.awaiting_review).to contain_exactly(job)
    end
  end

  describe ".least_recently_attempted_first" do
    it "puts the untried jobs first, oldest first, so a posting that keeps failing does not block the others" do
      job.update!(review_attempted_at: 1.day.ago)
      older, newer = create_pair(:job, :proposed_by_scan, company:)

      expect(Job.awaiting_review.least_recently_attempted_first).to eq([older, newer, job])
    end
  end

  describe "#suggest!" do
    it "drafts the listing and leaves the job in review" do
      job.suggest!(suggestion, posting:)

      expect(job.reload).to have_attributes(status: "pending_review", suggested_decision: "approve", suggested_reason: "Series A",
        location: "Remote (US)", salary: "$180K - $220K", employment_type: "Full-time", description: "Acme builds payroll on Rails.",
        chips: ["Backend"], entry_level: true)
    end

    it "keeps what an organizer wrote" do
      job.update!(location: "Oakland, CA", description: "Written by hand.", chips: ["Hotwire"], entry_level: false)

      job.suggest!(suggestion, posting:)

      expect(job.reload).to have_attributes(location: "Oakland, CA", description: "Written by hand.", chips: ["Hotwire"], entry_level: false, salary: "$180K - $220K")
    end

    it "changes nothing when an organizer decided while the review ran" do
      Job.find(job.id).archive!(reason: "Reposted")

      job.suggest!(suggestion, posting:)

      expect(job.reload).to have_attributes(status: "archived", suggested_decision: nil, description: nil)
    end

    it "fills the industry of the company while it is blank" do
      create(:company, industry: "Fintech")
      suggestion.industry = "Fintech"

      expect { job.suggest!(suggestion, posting:) }.to change { company.reload.industry }.to("Fintech")
    end
  end

  describe "#suggested_hold_reason" do
    it "is the reason of a suggestion to hold only, and #suggested_archive_reason of one to archive" do
      expect(build(:job, suggested_decision: "hold", suggested_reason: "Series D")).to have_attributes(suggested_hold_reason: "Series D", suggested_archive_reason: nil)
      expect(build(:job, suggested_decision: "archive", suggested_reason: "Closed")).to have_attributes(suggested_hold_reason: nil, suggested_archive_reason: "Closed")
    end
  end

  describe "#fetch_board_postings" do
    it "reads the board of the job's URL, and no other address" do
      allow(JobBoards::Greenhouse).to receive(:postings).and_return([posting])

      expect(job.fetch_board_postings).to eq([posting])
      expect(JobBoards::Greenhouse).to have_received(:postings).with(JobBoard.locate(job.url).org)
      expect(build(:job, url: "https://example.com/jobs/1").fetch_board_postings).to be_nil
    end
  end
end
