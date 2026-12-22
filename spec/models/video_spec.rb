require "rails_helper"

describe Video do
  describe ".meetup_recordings" do
    it "lists the videos recorded at an event, a special meetup that Luma files as community included" do
      recording = create(:video)
      special = create(:video, event: create(:event, name: "SF Ruby & Elixir Special", kind: "community"))
      create(:video, event: nil)

      expect(described_class.meetup_recordings).to contain_exactly(recording, special)
    end
  end

  describe ".conference_videos" do
    it "lists the videos of a conference" do
      talk = create(:video, :conference_talk)
      create(:video)

      expect(described_class.conference_videos).to contain_exactly(talk)
    end
  end

  it "keeps no blank text, so that a page falls back to the description" do
    expect(build(:video, summary: " ", series: "")).to have_attributes(summary: nil, series: nil)
  end

  describe ".newest_first" do
    it "orders the videos by the day they were recorded, then by their place on that day" do
      older = create(:video, recorded_on: Date.new(2026, 1, 22))
      second_talk = create(:video, :conference_talk, recorded_on: Date.new(2026, 11, 10), position: 1)
      first_talk = create(:video, :conference_talk, recorded_on: Date.new(2026, 11, 10), position: 0)

      expect(described_class.newest_first).to eq([first_talk, second_talk, older])
    end
  end

  describe "#watch_url" do
    subject(:video) { build(:video, youtube_id: "9-PWz9nbrT8") }

    it "links to the start of the video" do
      expect(video.watch_url).to eq("https://www.youtube.com/watch?v=9-PWz9nbrT8")
    end

    it "links to a second in the video" do
      expect(video.watch_url(start_second: 275)).to eq("https://www.youtube.com/watch?t=275&v=9-PWz9nbrT8")
    end
  end

  describe "#embed_url" do
    subject(:video) { build(:video, youtube_id: "9-PWz9nbrT8") }

    it "embeds the video without related videos from other channels, at a second, playing at once when asked" do
      expect(video.embed_url).to eq("https://www.youtube-nocookie.com/embed/9-PWz9nbrT8?rel=0")
      expect(video.embed_url(start_second: 275, autoplay: true)).to eq("https://www.youtube-nocookie.com/embed/9-PWz9nbrT8?autoplay=1&rel=0&start=275")
    end
  end

  it "accepts only a YouTube video id" do
    expect(build(:video, youtube_id: "https://youtu.be/9-PWz9nbrT8")).not_to be_valid
  end
end
