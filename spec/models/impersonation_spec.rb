require "rails_helper"

describe Impersonation do
  let(:impersonation) { create(:impersonation) }

  describe ".active" do
    it "leaves out the stopped and the expired ones" do
      create(:impersonation).stop
      create(:impersonation, created_at: (described_class::TTL + 1.minute).ago)

      expect(described_class.active).to contain_exactly(impersonation)
    end
  end

  describe "#organizer" do
    it "is required at the start" do
      expect(build(:impersonation, organizer: nil)).not_to be_valid
    end

    it "leaves its name after the account is deleted" do
      name = impersonation.organizer.name
      impersonation.organizer.destroy!

      expect(impersonation.reload).to have_attributes(organizer: nil, organizer_name: name)
    end
  end
end
