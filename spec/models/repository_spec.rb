require "rails_helper"

describe Repository do
  describe ".sync" do
    let(:client) { instance_double(Github::Client) }

    it "reads the repositories that are new or a day old" do
      create(:repository, full_name: "marcoroth/herb")
      stale = create(:repository, full_name: "matz/spinel", stars_count: 1, synced_at: 2.days.ago)
      allow(client).to receive(:repository).and_return({"stargazers_count" => 2409, "description" => "Ruby AOT compiler", "language" => "C"})

      described_class.sync(%w[Marcoroth/herb matz/spinel crmne/ruby_llm], client:)

      expect(client).to have_received(:repository).twice
      expect(stale.reload.stars_count).to eq(2409)
      expect(described_class.find_by(full_name: "crmne/ruby_llm").language).to eq("C")
    end

    it "stops at the rate limit" do
      allow(client).to receive(:repository).and_raise(Github::Client::RateLimited)

      described_class.sync(%w[a/b c/d], client:)

      expect(client).to have_received(:repository).once
    end

    it "goes on when GitHub has no such repository" do
      allow(client).to receive(:repository).with("gone/gem").and_raise(Github::Client::NotFound)
      allow(client).to receive(:repository).with("matz/spinel").and_return({"stargazers_count" => 1})

      expect { described_class.sync(%w[gone/gem matz/spinel], client:) }.to change(described_class, :count).by(1)
    end
  end
end
