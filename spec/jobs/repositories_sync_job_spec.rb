require "rails_helper"

describe RepositoriesSyncJob do
  describe "#perform" do
    it "syncs each repository that the posts mention, drafts included" do
      create(:post, body: "https://github.com/matz/spinel")
      create(:post, :draft, body: "[Spinel](https://github.com/Matz/spinel) and [Herb](https://github.com/marcoroth/herb)")
      allow(Repository).to receive(:sync)

      described_class.perform_now

      expect(Repository).to have_received(:sync).with(%w[matz/spinel marcoroth/herb])
    end
  end
end
