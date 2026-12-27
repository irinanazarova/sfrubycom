require "rails_helper"

describe BotRun do
  describe ".expired" do
    it "finds the runs older than the time that they are kept" do
      expired = create(:bot_run, created_at: (described_class::RETENTION + 1.day).ago)
      create(:bot_run, created_at: (described_class::RETENTION - 1.day).ago)

      expect(described_class.expired).to eq([expired])
    end
  end
end
