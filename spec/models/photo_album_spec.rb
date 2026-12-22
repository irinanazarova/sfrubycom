require "rails_helper"

describe PhotoAlbum do
  describe "validations" do
    it "takes only https photo URLs" do
      expect(build(:photo_album)).to be_valid
      expect(build(:photo_album, photo_urls: ["http://photos.example.com/01.jpg"])).not_to be_valid
      expect(build(:photo_album, photo_urls: "https://photos.example.com/01.jpg")).not_to be_valid
    end

    it "belongs to a conference or to an event, not both" do
      expect(build(:photo_album, conference: build(:conference))).to be_valid
      expect(build(:photo_album, event: build(:event))).to be_valid
      expect(build(:photo_album, conference: build(:conference), event: build(:event))).not_to be_valid
    end
  end

  describe ".featured_first" do
    it "puts the featured albums first, then the rest by position" do
      second = create(:photo_album, position: 2)
      first = create(:photo_album, position: 1)
      featured = create(:photo_album, position: 3, featured: true)

      expect(described_class.featured_first).to eq([featured, first, second])
    end
  end

  describe "#photos_count" do
    it "counts the photos" do
      expect(build(:photo_album).photos_count).to eq(2)
    end
  end
end
