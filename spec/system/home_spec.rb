require "system_helper"

describe "Home" do
  let_it_be(:conference) { create(:conference, year: 2027, starts_on: 1.year.from_now.to_date) }
  let_it_be(:early_bird) { create(:ticket_tier, conference:, name: "Early bird", price_usd: 199, ends_on: 1.month.from_now.to_date) }
  let_it_be(:sponsored_conference) { create(:conference, year: 2026, starts_on: Date.new(2026, 11, 10), ends_on: Date.new(2026, 11, 12)) }
  let_it_be(:evil_martians) { create(:company, :with_logo, name: "Evil Martians", url: "https://evilmartians.com") }
  let_it_be(:buildkite) { create(:company, :with_logo, name: "Buildkite", url: "https://buildkite.com") }
  let_it_be(:datadog) { create(:company, name: "Datadog") }
  let_it_be(:next_meetup) { create(:event, name: "SF Ruby Meetup, January @ Datadog", host_company: datadog, starts_at: 1.week.from_now, registration_open: true) }

  before_all do
    create(:sponsorship, sponsor_tier: create(:sponsor_tier, conference: sponsored_conference, organizers: true, position: 0), company: evil_martians)
    create(:sponsorship, sponsor_tier: create(:sponsor_tier, conference: sponsored_conference, position: 1), company: buildkite)
  end

  it "invites to the next meetup first, sells the conference last and thanks last year's sponsors" do
    visit "/"

    expect(page).to have_title("SF Ruby - Where Ruby Startups Are Born")
    expect(page).to have_css("meta[name='description'][content*='Early bird tickets $199 until #{I18n.l(early_bird.ends_on, format: :month_day)}.']", visible: :all)
    expect(page).to have_link(href: conference.ticket_url("header"), class: "plausible-event-placement=header", text: "BUY TICKETS")
    within("nav[aria-label='Main']") { expect(page).to have_link(href: "/#conference", text: "CONF 2027") }
    expect(page).to have_css("nav[aria-label='More destinations'] a[href='/#conference']", text: "2027 conference", visible: :all)

    within("section[aria-labelledby='hero-title']") do
      expect(page).to have_css("h1", text: "Ruby was born in Japan. It grew up in San Francisco.", normalize_ws: true)
      expect(page).to have_css("img[alt^='A ruby made of small cubes floats above downtown San Francisco']")
      expect(page).to have_link("Come on #{I18n.l(next_meetup.local_date, format: :long_month_day)} at Datadog", href: next_meetup.luma_url, normalize_ws: true)
      expect(page).to have_link("Find a Ruby job", href: "/jobs")
    end

    within("#conference") do
      expect(page).to have_text("Year three.")
      expect(page).to have_css("h3", text: "Sponsor the 2027 conference")
      expect(page).to have_link("Sponsor 2027", href: "/sponsors")

      tickets = find_link(href: conference.ticket_url("home-conference"))
      expect(tickets).to have_text("Get tickets $199 until #{I18n.l(early_bird.ends_on, format: :month_day)}", normalize_ws: true)
      expect(tickets[:class]).to include("plausible-event-placement=home-conference")
    end

    within("section[aria-labelledby='ticker-title']") do
      expect(page).to have_css("#ticker-title", text: "Thank you, 2026 sponsors")
      expect(page).to have_css("img[alt='Evil Martians']")
    end
  end

  it "links each sponsor of the ticker only in its visible group, so the keyboard reaches a sponsor once per pass" do
    visit "/"

    within("section[aria-labelledby='ticker-title']") do
      expect(find("[aria-hidden='false']")).to have_link(href: "https://buildkite.com")
      expect(find("[aria-hidden='true']")).to have_no_link(href: "https://buildkite.com")
      expect(find("[aria-hidden='true']")).to have_css("img[alt='']")
    end
  end

  it "draws the logo of the organizers larger than the logo of a sponsor" do
    visit "/"

    within("section[aria-labelledby='ticker-title'] [aria-hidden='false']") do
      logo_height = ->(name) { first("img[alt='#{name}']").evaluate_script("this.getBoundingClientRect().height") }
      expect(logo_height.call("Evil Martians")).to be > logo_height.call("Buildkite")
    end
  end

  it "makes the case for Ruby with Garry Tan's opening address" do
    create(:video, youtube_id: Video::OPENING_ADDRESS_2026_YOUTUBE_ID, title: "Opening address", duration_seconds: 107)

    visit "/"

    within("#why-ruby") do
      expect(page).to have_css("a[aria-label='Watch Opening address'][href='/videos?v=#{Video::OPENING_ADDRESS_2026_YOUTUBE_ID}']")
      expect(page).to have_text("1:47")
      expect(page).to have_css("blockquote", text: "Ruby’s best years might be ahead of it.")
      expect(page).to have_css("dt", text: "4x")
      expect(page).to have_link("Why build on Ruby", href: "/why-ruby")
      expect(page).to have_link("How we measured", href: "/ruby-vs-python")

      find("a[aria-label='Watch Opening address']").click

      expect(page).to have_css("iframe[src*='embed/#{Video::OPENING_ADDRESS_2026_YOUTUBE_ID}?autoplay=1']")
    end
    expect(page).to have_current_path("/")
  end

  it "shows the next meetup and the places to find SF Ruby between meetups" do
    later_events = [2, 5, 9].map { create(:event, name: "Ruby event in #{it} weeks", starts_at: it.weeks.from_now) }

    visit "/"

    within("#meetup") do
      expect(page).to have_text("engineers from beginners to staff, and founders")
      expect(page).to have_css("h3", text: "SF Ruby Meetup, January @ Datadog")
      expect(page).to have_link("RSVP on Luma", href: next_meetup.luma_url)
      expect(page).to have_link("Past meetups, recordings and hosts", href: "/meetup")
      expect(page).to have_link("Propose a talk", href: "/speak")
      later_events.each { |event| expect(page).to have_link(event.name, href: event.luma_url) }
    end

    within("#all-year") do
      expect(page).to have_css("h2", text: "SF Ruby all year round")
      expect(page).to have_link("Slack", href: CommunityConfig.slack_url)
      expect(page).to have_link("Blog", href: "/blog")
      expect(page).to have_link("Startups", href: "/startups")
      expect(page).to have_no_link("News")
    end
  end

  it "gives the new jobs, the latest recording and the latest post before it asks for anything" do
    chime = create(:company, name: "Chime")
    create(:job, company: chime, title: "Staff Engineer", slug: "staff-engineer")
    create(:job, company: chime, title: "New Grad Engineer", slug: "new-grad-engineer")
    create(:post, title: "December at Sentry", slug: "december-at-sentry", published_at: 1.day.ago)
    chapter = create(:video_chapter, video: create(:video), start_second: 90, talk: create(:talk, title: "Autoloading in Rails"))

    visit "/"

    expect(page.all("section[id]").pluck(:id) & %w[why-ruby meetup jobs all-year conference]).to eq(%w[why-ruby meetup jobs all-year conference])
    within("#jobs") do
      expect(page).to have_link("2 open roles at 1 company", href: "/jobs")
      expect(page).to have_link("Staff Engineer", href: "/jobs#staff-engineer")
      expect(page).to have_link("New Grad Engineer Entry level", href: "/jobs#new-grad-engineer")
      expect(page).to have_link("Make a profile", href: "/my/profile")
      expect(page).to have_link("Become a sponsor", href: "/sponsors")
    end

    within("#meetup") { expect(page).to have_link("1:30 Autoloading in Rails", href: chapter.watch_url) }
    within("#all-year") { expect(page).to have_link("December at Sentry", href: "/blog/december-at-sentry") }
  end

  it "plays the opening address in place, and leaves a meetup recording a link to YouTube" do
    create(:video, youtube_id: Video::OPENING_ADDRESS_2026_YOUTUBE_ID, title: "Opening address")
    recording = create(:video_chapter, video: create(:video)).video

    visit "/"
    page.execute_script("document.addEventListener('click', (event) => event.preventDefault())")

    find("#meetup a[href='#{recording.watch_url}'].video").click
    expect(page).to have_no_css("#meetup iframe")
    expect(page).to have_css("#meetup a[href='#{recording.watch_url}'].video")

    find("#why-ruby a[aria-label='Watch Opening address']").click
    expect(page).to have_css("#why-ruby iframe[title='Opening address']")
  end

  it "shows the opening address as a link again after a visit to another page and back" do
    create(:video, youtube_id: Video::OPENING_ADDRESS_2026_YOUTUBE_ID, title: "Opening address")

    visit "/"
    find("#why-ruby a[aria-label='Watch Opening address']").click
    expect(page).to have_css("#why-ruby iframe[title='Opening address']")

    within("#why-ruby") { click_on "Why build on Ruby" }
    expect(page).to have_css("h1", text: "Build your startup on Ruby")
    page.go_back

    expect(page).to have_css("#why-ruby a[aria-label='Watch Opening address']")
    expect(page).to have_no_css("#why-ruby iframe")
  end

  it "leaves out the jobs, the recording and the video without records" do
    visit "/"

    expect(page).to have_no_css("#jobs")
    expect(page).to have_no_text("Missed one?")
    expect(page).to have_no_link(href: %r{/videos\?v=})
  end

  it "points to Luma when no meetup is on the calendar" do
    travel_to(next_meetup.ends_at + 1.day) do
      visit "/"

      within("section[aria-labelledby='hero-title']") { expect(page).to have_link("Come to the meetup", href: "/meetup") }
      within("#meetup") { expect(page).to have_link("Follow us on Luma", href: CommunityConfig.luma_url) }
    end
  end

  it "drops the conference link, the section and the tickets once the conference is over" do
    create(:ticket_tier, conference:, name: "Door", price_usd: 299, ends_on: nil, position: 1)

    travel_to(conference.ends_on + 2.days) do
      visit "/"

      within("nav[aria-label='Main']") { expect(page).to have_no_link(href: "/#conference") }
      expect(page).to have_no_css("nav[aria-label='More destinations'] a[href='/#conference']", visible: :all)
      expect(page).to have_no_css("#conference")
      expect(page).to have_no_css("meta[name='description'][content*='tickets']", visible: :all)
    end
  end
end
