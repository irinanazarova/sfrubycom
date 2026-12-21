require "system_helper"

describe "Photos" do
  before do
    create(:photo_album, title: "Conference Film Roll 1", featured: true, photo_urls: %w[https://photos.example.com/a.jpg https://photos.example.com/b.jpg])
    create(:photo_album, title: "Conference Film Roll 2", photo_urls: %w[https://photos.example.com/c.jpg])
  end

  it "opens a photo full screen and steps through the photos of every album" do
    visit "/photos"

    click_on "Conference Film Roll 1, photo 2"

    within("dialog[open]") do
      expect(page).to have_css("img[src='https://photos.example.com/b.jpg']")
      expect(page).to have_text("2 / 3")

      click_on "Next photo"
      expect(page).to have_css("img[src='https://photos.example.com/c.jpg']")
      expect(page).to have_text("3 / 3")

      click_on "Next photo"
      expect(page).to have_text("1 / 3")

      click_on "Close"
    end

    expect(page).to have_no_css("dialog[open]")
  end

  it "opens the email sheet to share photos" do
    visit "/photos"

    click_on "Share your photos"

    within("dialog[open]") do
      expect(page).to have_link("Open in email app", href: "mailto:#{CommunityConfig.conference_email}?subject=Share%20Photos%20from%20SF%20Ruby")
    end
  end
end
