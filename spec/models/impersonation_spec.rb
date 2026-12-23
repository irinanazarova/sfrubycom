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

  describe "#user" do
    it "is required at the start" do
      expect(build(:impersonation, user: nil)).not_to be_valid
    end

    it "is empty after the person's account is deleted, and nothing is active" do
      impersonation.user.destroy!

      expect(impersonation.reload.user).to be_nil
      expect(described_class.active).to be_empty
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
