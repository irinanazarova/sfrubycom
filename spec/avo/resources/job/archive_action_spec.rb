require "rails_helper"

describe Avo::Resources::Job::ArchiveAction do
  subject(:action) { described_class.new }

  describe "#handle" do
    let(:job) { create(:job) }
    let(:replacement) { create(:job) }

    it "archives the jobs with the reason and the replacement" do
      action.handle(query: [job], fields: {reason: "Reposted", replaced_by_id: replacement.id.to_s})

      expect(job.reload).to have_attributes(status: "archived", archive_reason: "Reposted", replaced_by: replacement)
    end

    it "takes the suggested reason when the organizer gives none" do
      job.update!(suggested_decision: "archive", suggested_reason: "No Ruby in the stack")

      action.handle(query: [job], fields: {reason: ""})

      expect(job.reload.archive_reason).to eq("No Ruby in the stack")
    end

    it "asks for a reason" do
      action.handle(query: [job], fields: {reason: " "})

      expect(job.reload).to be_live
      expect(action.response[:messages]).to include(hash_including(type: :error))
    end
  end
end
