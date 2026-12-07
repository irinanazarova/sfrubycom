require "rails_helper"

describe Video::Chapter do
  describe "#open_mic_slot?" do
    let(:video) { build(:video) }

    let(:chapter) { ->(title, start_second, open_mic: false) { build(:video_chapter, video:, talk: build(:talk, title:), start_second:, open_mic:) } }

    it "puts a slot shorter than twelve minutes before the next talk in the open mic" do
      expect(chapter.call("Error budgets", 600).open_mic_slot?(chapter.call("Next", 600 + 11.minutes))).to be(true)
      expect(chapter.call("Error budgets", 600).open_mic_slot?(chapter.call("Next", 600 + 12.minutes))).to be(false)
    end

    it "counts a talk with no known length as a main talk: the last one, the first one at 0, one with no start" do
      expect(chapter.call("Error budgets", 600).open_mic_slot?(nil)).to be(false)
      expect(chapter.call("Error budgets", 0).open_mic_slot?(chapter.call("Next", 60))).to be(false)
      expect(chapter.call("Error budgets", nil).open_mic_slot?(chapter.call("Next", 60))).to be(false)
    end

    it "puts an announcement or a hiring call in the open mic by its title, and a slot the source marks" do
      expect(chapter.call("Announcements & hiring", 600).open_mic_slot?(nil)).to be(true)
      expect(chapter.call("Lightning round", 600, open_mic: true).open_mic_slot?(nil)).to be(true)
    end
  end
end
