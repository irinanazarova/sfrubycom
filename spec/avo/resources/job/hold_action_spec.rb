require "rails_helper"

describe Avo::Resources::Job::HoldAction do
  subject(:action) { described_class.new }

  describe "#handle" do
    let(:job) { create(:job, :pending_review) }

    it "holds the jobs with the reason" do
      action.handle(query: [job], fields: {reason: "Series D, not a sponsor"})

      expect(job.reload).to have_attributes(status: "held", hold_reason: "Series D, not a sponsor")
    end

    it "asks for a reason" do
      action.handle(query: [job], fields: {reason: ""})

      expect(job.reload).to be_pending_review
      expect(action.response[:messages]).to include(hash_including(type: :error))
    end
  end
end
