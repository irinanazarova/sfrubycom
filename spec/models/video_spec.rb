require "rails_helper"

describe Video do
  describe ".meetup_recordings" do
    it "lists the videos of meetups" do
      recording = create(:video)
      create(:video, event: create(:event, kind: "workshop"))
      create(:video, event: nil)

      expect(described_class.meetup_recordings).to eq([recording])
    end
  end

  describe ".newest_first" do
    it "orders the videos by the start of their event" do
      older = create(:video, event: create(:event, starts_at: Time.zone.local(2026, 1, 22, 19)))
      newer = create(:video, event: create(:event, starts_at: Time.zone.local(2026, 8, 25, 18)))

      expect(described_class.newest_first).to eq([newer, older])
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

  it "accepts only a YouTube video id" do
    expect(build(:video, youtube_id: "https://youtu.be/9-PWz9nbrT8")).not_to be_valid
  end
end
