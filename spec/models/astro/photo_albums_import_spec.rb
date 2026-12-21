require "rails_helper"

describe Astro::PhotoAlbumsImport do
  subject(:import) { described_class.new(astro:) }

  let(:astro) { AstroData.new(root: Rails.root.join("spec/fixtures/astro")) }

  let_it_be(:conference) { create(:conference, year: 2025) }
  let_it_be(:meetup) { create(:event, starts_at: Time.find_zone("America/Los_Angeles").local(2026, 1, 22, 18)) }

  it "imports the albums with the URLs of their photos, and ties a conference album to its conference and a meetup album to the event on its local date (a 6 pm Pacific meetup starts on the next UTC day)" do
    import.call

    film = PhotoAlbum.find_by!(slug: "conf2025-film1")
    expect(film).to have_attributes(title: "Conference Film Roll 1", author: "Bruno Bornsztein", featured: true, conference:, event: nil,
      photo_urls: %w[film1_01 film1_03].map { "https://storage.googleapis.com/sfruby-photo-gallery/conf2025-film1/#{it}.jpg" })
    expect(PhotoAlbum.find_by!(slug: "meetup-jan-2026")).to have_attributes(event: meetup, conference: nil, author: nil, featured: false)
    expect(PhotoAlbum.featured_first.pluck(:slug)).to eq(%w[conf2025-film1 meetup-jan-2026])
  end

  it "deletes the albums that left the file" do
    gone = create(:photo_album)

    import.call

    expect(PhotoAlbum.exists?(gone.id)).to be(false)
  end

  it "can run again" do
    import.call

    expect { import.call }.not_to change { PhotoAlbum.pluck(:id, :photo_urls) }
  end
end
