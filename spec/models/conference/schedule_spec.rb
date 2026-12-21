require "rails_helper"

describe Conference::Schedule do
  subject(:schedule) { described_class.new(conference) }

  let_it_be(:conference) { create(:conference, starts_on: Date.new(2030, 9, 9), ends_on: Date.new(2030, 9, 10)) }
  let_it_be(:first_day) { create(:conference_day, conference:, date: conference.starts_on) }
  let_it_be(:second_day) { create(:conference_day, conference:, date: conference.ends_on) }
  let_it_be(:pacific) { ActiveSupport::TimeZone[conference.time_zone] }
  let_it_be(:main) { create(:schedule_block, :with_talk, conference:, track: "main", starts_at: pacific.parse("2030-09-09 10:00")) }
  let_it_be(:blackbox) { create(:schedule_block, :with_talk, conference:, track: "blackbox", starts_at: pacific.parse("2030-09-09 10:00")) }
  let_it_be(:lunch) { create(:schedule_block, :pause, conference:, starts_at: pacific.parse("2030-09-09 12:00")) }
  let_it_be(:closing) { create(:schedule_block, :with_talk, conference:, starts_at: pacific.parse("2030-09-10 17:00")) }
  let_it_be(:party) { create(:schedule_block, :event, conference:, starts_at: pacific.parse("2030-09-10 19:00")) }

  describe "#days" do
    it "puts each block on its local day, with the blocks that start together in one row" do
      expect(schedule.days.map { [it.number, it.rows] }).to eq([[1, [[main, blackbox], [lunch]]], [2, [[closing], [party]]]])
    end
  end

  describe "#next_day" do
    it "is the day after, and none after the last day" do
      expect(schedule.next_day(schedule.days.first).day).to eq(second_day)
      expect(schedule.next_day(schedule.days.last)).to be_nil
    end
  end

  describe "#day_of_speaker" do
    it "is the day of the speaker's talk, and none for a person who does not speak" do
      expect(schedule.day_of_speaker(main.talks.first.people.first.slug).day).to eq(first_day)
      expect(schedule.day_of_speaker(closing.talks.first.people.first.slug).day).to eq(second_day)
      expect(schedule.day_of_speaker("nobody")).to be_nil
    end
  end

  describe "#selected_day" do
    it "is the day of the speaker, else the first day" do
      expect(schedule.selected_day(closing.talks.first.people.first.slug).day).to eq(second_day)
      expect(schedule.selected_day.day).to eq(first_day)
    end
  end

  describe "#talks" do
    it "lists the talks in stage order" do
      expect(schedule.talks).to eq([*main.talks, *blackbox.talks, *closing.talks])
    end
  end
end
