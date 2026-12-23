require "rails_helper"

describe VideosHelper do
  let(:row) { ->(video, chapter: nil, category: "talks") { Video::Playlist::Row.new(video:, chapter:, category:) } }

  describe "#video_row_byline" do
    it "names the speakers of a talk with the company of the first one" do
      talk = create(:talk)
      talk.speakers.create!(person: create(:person, name: "Ada Lovelace"), company: create(:company, name: "Analytical"), position: 0)
      talk.speakers.create!(person: create(:person, name: "Alan Turing"), position: 1)
      chapter = create(:video_chapter, talk:)

      expect(helper.video_row_byline(row.call(chapter.video, chapter:))).to eq("Ada Lovelace, Alan Turing (Analytical)")
    end

    it "names the guest of an interview with the role, or the host when there is no guest, and nobody for a full recording" do
      interview = build(:video, :interview, presenter_company: build(:company, name: "Gusto"))

      expect(helper.video_row_byline(row.call(interview))).to eq("Edward Kim, Co-Founder & CTO (Gusto)")
      expect(helper.video_row_byline(row.call(build(:video, :interview, presenter_name: nil)))).to eq("Hosted by Irina Nazarova")
      expect(helper.video_row_byline(row.call(build(:video), category: "meetups"))).to be_nil
    end
  end

  describe "#talk_credits" do
    it "names each speaker with their own company" do
      talk = create(:talk)
      talk.speakers.create!(person: create(:person, name: "Ada Lovelace"), company: create(:company, name: "Analytical"), position: 0)
      talk.speakers.create!(person: create(:person, name: "Alan Turing"), position: 1)

      expect(helper.talk_credits(talk.reload)).to eq("Ada Lovelace (Analytical) & Alan Turing")
    end

    it "has nothing for a talk without speakers" do
      expect(helper.talk_credits(create(:talk))).to be_nil
    end
  end

  describe "#video_row_source" do
    it "names the meetup, the conference, the series, or the channel" do
      expect(helper.video_row_source(row.call(build(:video, event: build(:event, name: "SF Ruby Meetup, July @ Sentry"))))).to eq("SF Ruby Meetup, July @ Sentry")
      expect(helper.video_row_source(row.call(build(:video, :conference_talk, conference: build(:conference, name: "SF Ruby Conference 2025"))))).to eq("SF Ruby Conference 2025")
      expect(helper.video_row_source(row.call(build(:video, :interview)))).to eq("Startups on Rails")
      expect(helper.video_row_source(row.call(build(:video, :interview, series: nil)))).to eq("Evil Martians")
    end
  end
end
