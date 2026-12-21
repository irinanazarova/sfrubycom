require "rails_helper"

describe Astro::TeamsImport do
  subject(:import) { described_class.new(astro:) }

  let(:astro) { AstroData.new(root: Rails.root.join("spec/fixtures/astro")) }
  let!(:conference) { create(:conference, year: 2026) }

  it "imports each company of the 2026 snapshot as a team with its Cloud Cards, and a company name without its legal suffix" do
    import.call

    expect(conference.teams.map { [it.company.name, it.attendees_count, it.cloud_cards.map(&:person_name)] })
      .to contain_exactly(["Evil Martians", 3, ["Ada Lovelace", "Grace Hopper"]], ["Workshop Software", 2, []])
  end

  it "attaches the sprite of a card whose image the Astro site has" do
    import.call

    expect(CloudCard.all.to_h { [it.person_name, it.sprite.attached?] }).to eq("Ada Lovelace" => true, "Grace Hopper" => false)
  end

  it "finds a company that another import created" do
    martians = create(:company, slug: "evilmartians", name: "Evil Martians")

    import.call

    expect(martians.conference_teams.sole.attendees_count).to eq(3)
  end

  it "deletes the teams and the cards that left the snapshot" do
    gone_team = create(:conference_team, conference:)
    import.call
    gone_card = create(:cloud_card, team: conference.teams.first)

    import.call

    expect(Conference::Team.exists?(gone_team.id)).to be(false)
    expect(CloudCard.exists?(gone_card.id)).to be(false)
  end

  it "can run again" do
    import.call

    expect { import.call }.not_to change { [Conference::Team.count, CloudCard.count, Company.count, ActiveStorage::Attachment.count] }
  end
end
