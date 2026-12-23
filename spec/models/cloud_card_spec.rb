require "rails_helper"

describe CloudCard do
  describe ".daily_crowd" do
    let_it_be(:team) { create(:conference_team, attendees_count: 6) }
    let_it_be(:cards) { create_list(:cloud_card, 6, :with_sprite, team:) }
    let_it_be(:card_without_sprite) { create(:cloud_card, team:) }

    let(:new_years_eve) { Date.new(2026, 12, 31) }

    it "brings everyone who has a sprite when they all fit" do
      expect(described_class.daily_crowd(new_years_eve)).to match_array(cards)
    end

    it "brings the same people all day and other people on other days" do
      stub_const("CloudCard::DAILY_CROWD_SIZE", 2)

      today = described_class.daily_crowd(new_years_eve).ids
      week = (new_years_eve..new_years_eve + 6).map { described_class.daily_crowd(it).ids.sort }

      expect(today.size).to eq(2)
      expect(described_class.daily_crowd(new_years_eve).ids).to match_array(today)
      expect(week.uniq.size).to be > 1
    end
  end
end
