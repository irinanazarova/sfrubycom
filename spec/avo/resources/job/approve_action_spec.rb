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

    it "names the jobs it could not approve and why" do
      incomplete = create(:job, :pending_review, description: nil)

      action.handle(query: [job, incomplete])

      expect(job.reload).to be_live
      expect(incomplete.reload).to be_pending_review
      expect(action.response[:messages]).to include(hash_including(type: :error, body: include(incomplete.slug, "Description can't be blank")))
    end
  end
end
