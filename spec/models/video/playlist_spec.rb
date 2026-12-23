require "rails_helper"

describe Video::Playlist do
  subject(:playlist) { described_class.new(Video.includes(chapters: :talk), filters:) }

  let(:filters) { {} }

  let_it_be(:meetup) { create(:video, youtube_id: "meetup00001", recorded_on: Date.new(2026, 2, 26), summary: "The whole meetup.") }
  let_it_be(:main_talk) { create(:video_chapter, video: meetup, position: 0, start_second: 60, summary: "Error budgets.") }
  let_it_be(:short_slot) { create(:video_chapter, video: meetup, position: 1, start_second: 2000, summary: "Who is hiring.", talk: create(:talk, title: "Hiring")) }
  let_it_be(:keynote) do
    create(:video, :conference_talk, youtube_id: "keynote0001", recorded_on: Date.new(2025, 11, 19)).tap do
      create(:video_chapter, video: it, talk: create(:talk, kind: "keynote", description: "The opening keynote."))
    end
  end
  let_it_be(:interview) { create(:video, :interview, youtube_id: "interview01", recorded_on: Date.new(2025, 7, 16)) }

  it "has a category for every kind of talk" do
    expect(described_class::CATEGORY_BY_TALK_KIND.keys).to match_array(Talk::KINDS)
  end

  describe "#rows" do
    it "lists a meetup's talks in order, then its full recording, then older videos" do
      expect(playlist.rows.map { [it.video, it.chapter, it.category] }).to eq([
        [meetup, main_talk, "meetups"], [meetup, short_slot, "openmic"], [meetup, nil, "meetups"],
        [keynote, keynote.chapters.sole, "keynotes"], [interview, nil, "studio"]
      ])
    end

    it "gives a row the summary of its talk, of its whole video, or none for an open mic slot" do
      expect(playlist.rows.map(&:summary)).to eq(["Error budgets.", nil, "The whole meetup.", "The opening keynote.", "Scaling a Rails-built unicorn."])
    end
  end

  describe "#results" do
    it "keeps the rows of the chosen category" do
      filters["category"] = "openmic"

      expect(playlist.results.map(&:chapter)).to eq([short_slot])
    end

    it "keeps every row for an unknown category" do
      filters["category"] = "bloopers"

      expect(playlist.results.size).to eq(5)
    end
  end

  describe "#playing" do
    it "plays the chosen talk of a recording, at its start" do
      filters.merge!("v" => "meetup00001", "t" => "2000")

      expect(playlist.playing.chapter).to eq(short_slot)
      expect(playlist).to be_chosen
    end

    it "plays the newest row of the category when nothing is chosen" do
      filters["category"] = "studio"

      expect(playlist.playing.video).to eq(interview)
      expect(playlist).not_to be_chosen
    end
  end

  describe "#playing?" do
    it "marks only the row that a visitor chose, also when rows start at the same second" do
      recording = create(:video, recorded_on: Date.new(2026, 12, 15))
      create(:video_chapter, video: recording, position: 0, start_second: 0)
      create(:video_chapter, video: recording, position: 1, start_second: nil)

      expect(playlist.rows).to all(satisfy do |row|
        choice = described_class.new(Video.includes(chapters: :talk), filters: playlist.params_to_play(row).transform_values(&:to_s))
        choice.rows.select { choice.playing?(it) } == [row]
      end)
    end

    it "plays the first row at that second for a link without a part" do
      first_talk = create(:video_chapter, video: create(:video, youtube_id: "december001"), position: 0, start_second: 0)
      filters["v"] = "december001"

      expect(playlist.playing.chapter).to eq(first_talk)
    end

    ["-1", "7", "9" * 30].each do |part|
      it "plays the first row at that second for the unknown part #{part}" do
        first_talk = create(:video_chapter, video: create(:video, youtube_id: "december001"), position: 0, start_second: 0)
        filters.merge!("v" => "december001", "part" => part)

        expect(playlist.playing.chapter).to eq(first_talk)
      end
    end
  end

  describe "#categories" do
    it "counts the rows of each category that has any, in a fixed order" do
      expect(playlist.categories.map { [it.key, it.count] }).to eq([["studio", 1], ["meetups", 2], ["openmic", 1], ["keynotes", 1]])
    end
  end

  describe "#params_to_play" do
    it "keeps the category and leaves out a start at 0" do
      filters["category"] = "meetups"

      expect(playlist.params_to_play(playlist.rows.first)).to eq("category" => "meetups", "v" => "meetup00001", "t" => 60)
      expect(playlist.params_to_play(playlist.rows.third)).to eq("category" => "meetups", "v" => "meetup00001")
    end
  end
end
