require "system_helper"

describe "Home" do
  let_it_be(:conference) { create(:conference, year: 2027, starts_on: 1.year.from_now.to_date) }
  let_it_be(:early_bird) { create(:ticket_tier, conference:, name: "Early bird", price_usd: 199, ends_on: 1.month.from_now.to_date) }
  let_it_be(:recap) { create(:conference, year: 2026, starts_on: Date.new(2026, 11, 10), ends_on: Date.new(2026, 11, 12)) }
  let_it_be(:evil_martians) { create(:company, :with_logo, name: "Evil Martians", url: "https://evilmartians.com") }
  let_it_be(:buildkite) { create(:company, :with_logo, name: "Buildkite", url: "https://buildkite.com") }
  let_it_be(:keynote) do
    create(:talk, event: nil, conference: recap, kind: "keynote", title: "Solid Queue: two years on Rails").tap do |talk|
      create(:talk_speaker, talk:, person: create(:person, name: "Rosa Gutiérrez"), company: create(:company, name: "37signals"))
    end
  end
  let_it_be(:keynote_video) { create(:video, :conference_talk, conference: recap, recorded_on: Date.new(2026, 11, 11), duration_seconds: 1500) }
  let_it_be(:next_meetup) { create(:event, name: "SF Ruby Meetup, January @ Datadog", starts_at: 1.week.from_now, registration_open: true) }

  before_all do
    create(:sponsorship, sponsor_tier: create(:sponsor_tier, conference: recap, organizers: true, position: 0), company: evil_martians)
    create(:sponsorship, sponsor_tier: create(:sponsor_tier, conference: recap, position: 1), company: buildkite)
    create(:video_chapter, video: keynote_video, talk: keynote)
  end

  it "sells the upcoming conference with the tier on sale, thanks last year's sponsors and shows its talks" do
    visit "/"

    expect(page).to have_title("San Francisco Ruby Conference 2027 - SF Ruby")
    expect(page).to have_css("meta[name='description'][content*='Early bird tickets $199 until #{I18n.l(early_bird.ends_on, format: :month_day)}.']", visible: :all)
    expect(page).to have_css("h1", text: "San Francisco Ruby Conference 2027", visible: :all)
    expect(page).to have_text("YEAR THREE")
    expect(page).to have_link(href: conference.ticket_url("header"), class: "plausible-event-placement=header", text: "BUY TICKETS")

    hero_tickets = find_link(href: conference.ticket_url("hero"))
    expect(hero_tickets).to have_text("GET 2027 TICKETS")
    expect(hero_tickets).to have_text("$199 EARLY BIRD · UNTIL #{I18n.l(early_bird.ends_on, format: :month_day).upcase}")
    expect(hero_tickets[:class]).to include("plausible-event-placement=hero")
    expect(find_link(href: conference.ticket_url("hero-dragon"))[:class]).to include("plausible-event-placement=hero-dragon")

    within(".px-ticker") do
      expect(page).to have_text("ORGANIZED BY")
      expect(page).to have_text("2026 SPONSORS")
    end

    within("#recap") do
      expect(page).to have_css("h2", text: "THANK YOU, 2026")
      expect(page).to have_css("h3", text: "DAY 2 · AI-LIGHT")
      within(find_link(href: "/videos?v=#{keynote_video.youtube_id}")) do
        expect(page).to have_text("KEYNOTE")
        expect(page).to have_text("Solid Queue: two years on Rails")
        expect(page).to have_text("Rosa Gutiérrez, 37signals")
        expect(page).to have_text("25 MIN")
      end
    end
  end

  it "links each sponsor of the ticker only in its visible group, so the keyboard reaches a sponsor once per pass" do
    visit "/"

    expect(find(".px-ticker__group[aria-hidden='false']")).to have_link(href: "https://buildkite.com")
    expect(find(".px-ticker__group[aria-hidden='true']")).to have_no_link(href: "https://buildkite.com")
    expect(find(".px-ticker__group[aria-hidden='true']")).to have_css("img[alt='']")
  end

  it "draws the logo of the organizers larger than the logo of a sponsor" do
    visit "/"

    within(".px-ticker__group[aria-hidden='false']") do
      logo_height = ->(name) { first("img[alt='#{name}']").evaluate_script("this.getBoundingClientRect().height") }
      expect(logo_height.call("Evil Martians")).to be > logo_height.call("Buildkite")
    end
  end

  it "shows the next meetup and the community links, without the news" do
    visit "/"

    within("#meetup") do
      expect(page).to have_css("h2", text: "SF Ruby Meetup, January @ Datadog")
      expect(page).to have_link("RSVP on Luma", href: next_meetup.luma_url)
      expect(page).to have_link("Recordings and hosts", href: "/meetup")
    end

    within("#community") do
      expect(page).to have_link("Ruby jobs", href: "/jobs")
      expect(page).to have_link("Slack", href: CommunityConfig.slack_url)
      expect(page).to have_no_link("News")
    end
  end
end
