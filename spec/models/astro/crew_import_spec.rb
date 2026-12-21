require "rails_helper"

describe Astro::CrewImport do
  subject(:import) { described_class.new(astro:) }

  let(:astro) { AstroData.new(root: Rails.root.join("spec/fixtures/astro")) }
  let!(:conference) { create(:conference, year: 2026) }

  it "imports the organizers and volunteers with their Cloud Cards and sprites" do
    import.call

    expect(conference.crew_members.map { [it.person.name, it.role, it.cloud_card_url, it.sprite.attached?] }).to contain_exactly(
      ["Irina Nazarova", "organizer", "https://cloud.example.com/irina", true],
      ["Ada Lovelace", "volunteer", "https://cloud.example.com/ada", false]
    )
  end

  it "keeps the name of a person the site already has, and deletes the members that left the file" do
    ada = create(:person, slug: "ada-lovelace", name: "Augusta Ada King")
    gone = create(:conference_crew_member, conference:)

    import.call

    expect(ada.reload.name).to eq("Augusta Ada King")
    expect(conference.crew_members.where(person: ada)).to exist
    expect(Conference::CrewMember.exists?(gone.id)).to be(false)
  end
end
