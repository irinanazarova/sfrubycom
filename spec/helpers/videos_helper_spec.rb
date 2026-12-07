require "rails_helper"

describe VideosHelper do
  describe "#video_timestamp" do
    it "shows hours only in a long video" do
      expect(helper.video_timestamp(0)).to eq("0:00")
      expect(helper.video_timestamp(275)).to eq("4:35")
      expect(helper.video_timestamp(4291)).to eq("1:11:31")
    end
  end

  describe "#talk_byline" do
    it "names the speakers and their companies once each" do
      github = build(:company, name: "GitHub")
      talk = build(:talk)
      talk.speakers.build(person: build(:person, name: "Adarsh Pandit"), company: github)
      talk.speakers.build(person: build(:person, name: "Marco Roth"), company: github)

      expect(helper.talk_byline(talk)).to eq("Adarsh Pandit & Marco Roth (GitHub)")
    end

    it "names only the speakers when no company is known" do
      talk = build(:talk)
      talk.speakers.build(person: build(:person, name: "Ben Sheldon"))

      expect(helper.talk_byline(talk)).to eq("Ben Sheldon")
    end
  end
end
