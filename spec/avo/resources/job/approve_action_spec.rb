require "rails_helper"

describe Avo::Resources::Job::ApproveAction do
  subject(:action) { described_class.new }

  describe "#handle" do
    let(:job) { create(:job, :pending_review) }

    it "puts the jobs on the board" do
      action.handle(query: [job])

      expect(job.reload).to be_live
      expect(action.response[:messages]).to include(hash_including(type: :success))
    end

    it "posts the jobs that went live to Slack" do
      already_live = create(:job)
      incomplete = create(:job, :pending_review, description: nil)

      SlackConfig.with(jobs_webhook_url: "https://hooks.example.com/services/T0/B0/x") do
        expect { action.handle(query: [job, already_live, incomplete]) }.to have_enqueued_job(NewJobsSlackJob).with([job.id]).exactly(:once)
      end
    end

    it "publishes the listing that the review drafted" do
      proposed = create(:job, :proposed_by_scan)
      proposed.suggest!(Job::Suggestion.new(decision: "approve", reason: "Series A", location: "Remote (US)", salary: "Not disclosed",
        employment_type: "Full-time", description: "Acme builds payroll on Rails.", chips: ["Backend"]))

      action.handle(query: [proposed])

      expect(proposed.reload).to have_attributes(status: "live", description: "Acme builds payroll on Rails.", chips: ["Backend"])
    end

    it "names the jobs it could not approve and why" do
      incomplete = create(:job, :pending_review, description: nil)

      action.handle(query: [job, incomplete])

      expect(job.reload).to be_live
      expect(incomplete.reload).to be_pending_review
      expect(action.response[:messages]).to include(hash_including(type: :error, body: include(incomplete.slug, "Description can't be blank")))
    end
  end
end
