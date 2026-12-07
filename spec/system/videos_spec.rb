require "system_helper"

describe "Videos" do
  let_it_be(:meetup) { create(:video, youtube_id: "meetup00001", recorded_on: Date.new(2026, 2, 26)) }
  let_it_be(:error_budgets) do
    talk = create(:talk, title: "Error budgets", event: meetup.event)
    talk.speakers.create!(person: create(:person, name: "Grace Hopper"), company: create(:company, name: "Sentry"))
    create(:video_chapter, video: meetup, talk:, position: 0, start_second: 60, summary: "Grace Hopper spends an error budget.")
  end
  let_it_be(:interview) do
    create(:video, :interview, youtube_id: "interview01", recorded_on: Date.new(2025, 7, 16), presenter_company: create(:company, name: "Gusto"))
  end

  it "plays a talk from the playlist and filters the playlist by category" do
    visit "/videos"

    expect(page).to have_css("h2", text: "Error budgets")
    expect(page).to have_css("iframe[src*='embed/meetup00001?rel=0&start=60']")

    click_on "Edward Kim, Co-Founder & CTO (Gusto)"

    expect(page).to have_css("h2", text: "Edward Kim (Gusto) - Startups on Rails")
    expect(page).to have_css("iframe[src*='embed/interview01?autoplay=1']")

    within("nav[aria-label='Categories']") { click_on "Meetups" }

    expect(page).to have_link("Full recording")
    expect(page).to have_no_link("Edward Kim, Co-Founder & CTO (Gusto)")
    expect(page).to have_css("h2", text: "Edward Kim (Gusto) - Startups on Rails")
  end
end
