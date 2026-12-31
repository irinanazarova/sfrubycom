require "rails_helper"

describe Proposal::Draft do
  let(:draft) { create(:proposal_draft) }

  it "is kept only when nothing but the sign-in is missing" do
    expect(build(:proposal_draft)).to be_valid
    expect(build(:proposal_draft, content: {title: "Only a title"})).to be_invalid
  end

  describe ".find_by_link" do
    it "finds the draft for a week" do
      token = draft.link_token

      expect(described_class.find_by_link(token)).to eq(draft)
      travel 8.days
      expect(described_class.find_by_link(token)).to be_nil
    end

    it "finds nothing by a plain id" do
      expect(described_class.find_by_link(draft.id.to_s)).to be_nil
      expect(described_class.find_by_link(nil)).to be_nil
    end
  end

  describe ".expired" do
    it "has the drafts older than a week" do
      old = create(:proposal_draft, created_at: 8.days.ago)
      draft

      expect(described_class.expired).to eq([old])
    end
  end
end
