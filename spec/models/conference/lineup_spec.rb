require "rails_helper"

describe Conference::Lineup do
  describe "#entries" do
    it "lists each speaker once with all their talks, the keynote speakers first, then by name" do
      conference = create(:conference)
      ada = create(:person, name: "Ada Lovelace")
      zed = create(:person, name: "Zed Shaw")
      bob = create(:person, name: "bob Martin")
      talk = create(:talk, event: nil, conference:)
      demo = create(:talk, event: nil, conference:, kind: "demo")
      keynote = create(:talk, event: nil, conference:, kind: "keynote")
      create(:talk_speaker, talk:, person: ada, role: "CTO", bio: "Wrote the first program.")
      create(:talk_speaker, talk: demo, person: ada)
      create(:talk_speaker, talk: keynote, person: zed)
      create(:talk_speaker, talk: create(:talk), person: bob)
      create(:talk_speaker, talk: create(:talk, event: nil, conference:), person: bob)

      entries = described_class.new(conference).entries

      expect(entries.map { it.person.name }).to eq(["Zed Shaw", "Ada Lovelace", "bob Martin"])
      expect(entries.second).to have_attributes(talks: contain_exactly(talk, demo), role: "CTO", bio: "Wrote the first program.", startup_demo?: true, keynote?: false)
      expect(entries.first).to be_keynote
      expect(entries.third.talks.size).to eq(1)
    end
  end
end
