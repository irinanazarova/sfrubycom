require "rails_helper"

describe Avo::Resources::Job::SuggestedDecisionFilter do
  describe "#apply" do
    it "lists the jobs with the chosen suggestion" do
      hold = create(:job, :pending_review, suggested_decision: "hold", suggested_reason: "Series D")
      create(:job, :pending_review)

      expect(described_class.new.apply(nil, Job.all, "hold")).to contain_exactly(hold)
    end
  end
end
