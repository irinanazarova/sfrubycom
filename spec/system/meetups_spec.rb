require "system_helper"

describe "Meetup" do
  let_it_be(:sentry) { create(:company, :with_logo, name: "Sentry", slug: "sentry", url: "https://sentry.io") }
  let_it_be(:profile) do
    create(:host_profile, company: sentry, tag: "Ruby SDK", ruby_connection: "Maintains sentry-ruby.",
      history: "Started in 2008 as a Django plugin.", ruby_ecosystem: "sentry-ruby reports errors from Rails.")
  end
  let_it_be(:project) { create(:open_source_project, company: sentry, name: "sentry-ruby", url: "https://github.com/getsentry/sentry-ruby") }
  let_it_be(:past_meetup) { create(:event, name: "SF Ruby Meetup, July @ Sentry", host_company: sentry, starts_at: Time.zone.local(2026, 7, 23, 1)) }
  let_it_be(:next_meetup) do
    create(:event, name: "SF Ruby Meetup, December @ Sentry", host_company: sentry, venue: "Sentry HQ",
      starts_at: 1.week.from_now, registration_open: true, spots_remaining: 12)
  end
  let_it_be(:talk) do
    create(:talk, title: "Error budgets", event: past_meetup).tap do |talk|
      create(:talk_speaker, talk:, person: create(:person, name: "Grace Hopper"), company: sentry)
    end
  end
  let_it_be(:job) { create(:job, company: sentry, slug: "sdk-engineer-sentry", title: "SDK Engineer, Ruby") }
  let_it_be(:recording) { create(:video, title: "SF Bay Area Ruby Meetup - July 2026", event: past_meetup) }

  before_all { create(:video_chapter, video: recording, talk:, start_second: 275) }

  it "shows the next meetup, the latest recordings and the hosts, and opens a host's details" do
    visit "/meetup"

    expect(page).to have_css("h2", text: "SF Ruby Meetup, December @ Sentry")
    expect(page).to have_text("12 spots left")
    expect(page).to have_link("RSVP on Luma", href: next_meetup.luma_url)

    within("#recordings") do
      expect(page).to have_text("SF Bay Area Ruby Meetup - July 2026")
      expect(page).to have_text("1 talk · Sentry")

      find("summary", text: "Show talks").click

      expect(page).to have_link("4:35 Grace Hopper (Sentry) · Error budgets", href: "https://www.youtube.com/watch?t=275&v=#{recording.youtube_id}")
    end

    expect(page).to have_css(".card", text: /hiring/i).and have_css(".card", text: "1 open role")

    click_on "Sentry"

    within("dialog#host-sentry") do
      expect(page).to have_css("h2", text: "Sentry")
      expect(page).to have_text("Started in 2008 as a Django plugin.")
      expect(page).to have_link("sentry-ruby", href: "https://github.com/getsentry/sentry-ruby")
      expect(page).to have_link("SDK Engineer, Ruby", href: "/jobs#sdk-engineer-sentry")
    end

    send_keys :escape

    expect(page).to have_no_css("dialog[open]")
  end

  it "lists every open role and every open source project of a host" do
    create(:job, company: sentry, title: "Backend Engineer")
    create(:open_source_project, company: sentry, name: "vernier")

    visit "/meetup"

    expect(page).to have_css(".card", text: "2 open roles")

    click_on "Sentry"

    within("dialog#host-sentry") do
      expect(page).to have_link("SDK Engineer, Ruby").and have_link("Backend Engineer")
      expect(page).to have_link("sentry-ruby").and have_link("vernier")
    end
  end
end
