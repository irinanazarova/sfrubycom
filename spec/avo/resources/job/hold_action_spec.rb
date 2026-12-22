require "rails_helper"

describe Avo::Resources::Job::HoldAction do
  subject(:action) { described_class.new }

  describe "#handle" do
    let(:job) { create(:job, :pending_review) }

    it "holds the jobs with the reason" do
      action.handle(query: [job], fields: {reason: "Series D, not a sponsor"})

      expect(job.reload).to have_attributes(status: "held", hold_reason: "Series D, not a sponsor")
    end

    it "takes the suggested reason when the organizer gives none, and the organizer's when there is one" do
      suggested, decided = create_pair(:job, :pending_review, suggested_decision: "hold", suggested_reason: "Series D, not a sponsor or host")

      action.handle(query: [suggested], fields: {reason: ""})
      action.handle(query: [decided], fields: {reason: "Public"})

      expect(suggested.reload).to have_attributes(status: "held", hold_reason: "Series D, not a sponsor or host")
      expect(decided.reload.hold_reason).to eq("Public")
    end

    it "asks for a reason" do
      action.handle(query: [job], fields: {reason: ""})

      expect(job.reload).to be_pending_review
      expect(action.response[:messages]).to include(hash_including(type: :error))
    end
  end
end
