require "rails_helper"

describe Conference::Room do
  subject(:room) { described_class.of(conference) }

  let_it_be(:conference) { create(:conference, year: 2026) }

  describe "#any?" do
    it "is empty without teams" do
      expect(room.any?).to be(false)
    end
  end

  describe "#bands" do
    it "puts the big teams in rows of three in the middle, the biggest row lowest and the biggest island of a row in its middle, and the small teams above and below them" do
      %w[A B C D].each_with_index { |name, index| create(:conference_team, conference:, company: create(:company, name: "Big #{name}"), attendees_count: 10 - index) }
      %w[A B C].each { create(:conference_team, conference:, company: create(:company, name: "Small #{it}")) }

      expect(room.bands.map { [it.big?, it.islands.map { it.company.name }] }).to eq([
        [false, ["Small C", "Small A"]],
        [true, ["Big D"]],
        [true, ["Big B", "Big A", "Big C"]],
        [false, ["Small B"]]
      ])
    end

    it "weighs a sponsor at a large-logo tier a fifth more, puts more Cloud Cards first among equals, and marks the organizers" do
      sponsor = create(:company, name: "Sponsor")
      organizers = create(:company, name: "Organizers")
      create(:conference_team, conference:, company: sponsor, attendees_count: 5)
      create(:conference_team, conference:, company: create(:company, name: "Plain"), attendees_count: 5)
      create(:conference_team, conference:, company: create(:company, name: "Plain with a card"), attendees_count: 5, people_with_cards: 1)
      create(:conference_team, conference:, company: organizers, attendees_count: 2)
      create(:sponsorship, sponsor_tier: create(:sponsor_tier, conference:, logo_size: "lg"), company: sponsor)
      create(:sponsorship, sponsor_tier: create(:sponsor_tier, conference:, logo_size: "xl", organizers: true), company: organizers)

      expect(room.bands.map { |band| band.islands.map { [it.company.name, it.headline_sponsor?, it.organizers?] } }).to eq([
        [["Organizers", false, true]],
        [["Plain with a card", false, false], ["Sponsor", true, false], ["Plain", false, false]]
      ])
    end
  end

  describe Conference::Room::Island do
    it "grows with the team" do
      sizes = [2, 3, 4, 8].map { described_class.new(team: build(:conference_team, attendees_count: it), headline_sponsor: false, organizers: false).size }

      expect(sizes).to eq(%w[sm md lg xl])
    end

    it "stands the people in even rows of at most seven, the fuller row lowest, with an empty seat for each attendee without a card" do
      island = described_class.new(team: create(:conference_team, attendees_count: 13, people_with_cards: 2), headline_sponsor: false, organizers: false)

      expect(island.rows.map(&:size)).to eq([6, 7])
      expect(island.rows.flatten.compact.size).to eq(2)
    end
  end
end
