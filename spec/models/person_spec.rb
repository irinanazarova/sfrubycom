require "rails_helper"

describe Person do
  describe "#latest_sprite" do
    let_it_be(:person) { create(:person) }

    it "comes from the talk held last, in whatever order the talks were saved" do
      latest = create(:talk_speaker, :with_sprite, person:, talk: create(:talk, event: create(:event, starts_at: Time.zone.local(2026, 12, 15), ends_at: Time.zone.local(2026, 12, 16))))
      create(:talk_speaker, :with_sprite, person:, talk: create(:talk, event: create(:event, starts_at: Time.zone.local(2026, 1, 22), ends_at: Time.zone.local(2026, 1, 23))))

      expect(person.latest_sprite.record).to eq(latest)
    end

    it "is nothing for a person with no sprite" do
      expect(person.latest_sprite).to be_nil
    end
  end
end
