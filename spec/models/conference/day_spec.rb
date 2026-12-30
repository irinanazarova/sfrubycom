require "rails_helper"

describe Conference::Day do
  let(:conference) { build(:conference, starts_on: Date.new(2026, 11, 10), ends_on: Date.new(2026, 11, 12)) }

  describe "#number" do
    it "counts the days from the first day of the conference" do
      expect(build(:conference_day, conference:, date: Date.new(2026, 11, 12)).number).to eq(3)
    end
  end

  describe "validations" do
    it "falls within the conference" do
      day = build(:conference_day, conference:, date: Date.new(2026, 11, 13))

      expect(day).not_to be_valid
      expect(day.errors[:date]).to include("must be a day of the conference")
    end

    it "takes only a list of links with a label and a url" do
      day = create(:conference_day)
      schedule = {"label" => "Schedule", "url" => "/2026"}

      expect([[], [schedule], "[]", schedule, [schedule.except("url")], [schedule.merge("label" => "")]].map { |links| day.update(links:) })
        .to eq([true, true, false, false, false, false])
    end
  end
end
