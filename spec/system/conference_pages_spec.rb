require "system_helper"

describe "Conference pages" do
  let_it_be(:conference) { create(:conference, year: 2026, starts_on: Date.new(2026, 11, 10), ends_on: Date.new(2026, 11, 11)) }
  let_it_be(:pacific) { ActiveSupport::TimeZone[conference.time_zone] }
  let_it_be(:grace) { create(:person, name: "Grace Hopper", socials: ["https://github.com/grace"]) }
  let_it_be(:linus) { create(:person, name: "Linus Pauling") }

  before_all do
    create(:conference_day, conference:, theme: "AI-heavy")
    create(:conference_day, conference:, date: conference.ends_on, theme: "Scale")
    first = create(:schedule_block, conference:, audience: "small_teams", starts_at: pacific.parse("2026-11-10 10:05"))
    create(:conversation_group, schedule_block: first, title: "Big teams: agentic coding", audience: "big_teams", host_names: ["Mike Dalton"])
    second = create(:schedule_block, conference:, starts_at: pacific.parse("2026-11-11 10:05"))
    [[first, grace, "Machine trust", "Fin"], [second, linus, "Vitamin Rails", nil]].each do |block, person, cfp_title, company_name|
      talk = create(:talk, event: nil, conference:, slug: "2026-#{person.slug}", cfp_title:, cfp_abstract: "Why #{cfp_title.downcase} matters.")
      create(:talk_speaker, talk:, person:, company: company_name && create(:company, name: company_name), role: "Engineer")
      create(:schedule_block_slot, schedule_block: block, talk:)
    end
  end

  it "shows the schedule by day, and opens a speaker's talk from the schedule and from the link" do
    visit "/2026"

    within("#day1") do
      expect(page).to have_css("h3", text: /AI-heavy/i)
      expect(page).to have_text("Big teams: agentic coding")
      expect(page).to have_text("with Mike Dalton")
    end
    expect(page).to have_no_css("#day2", visible: true)

    click_on "Machine trust"

    within("dialog#speaker-grace-hopper") do
      expect(page).to have_css("h2", text: "Grace Hopper")
      expect(page).to have_text("Why machine trust matters.")
      expect(page).to have_link(href: "https://github.com/grace")
    end
    expect(page).to have_current_path("/2026?speaker=grace-hopper")

    send_keys :escape

    expect(page).to have_no_css("dialog[open]")
    expect(page).to have_current_path("/2026")

    find("a", text: /Day 2 · Scale/i).click

    expect(page).to have_css("#day2 h3", text: /Scale/i)
    expect(page).to have_no_css("#day1", visible: true)
    expect(page).to have_current_path(%r{/2026#day2\z}, url: true)

    visit "/2026?speaker=linus-pauling"

    within("dialog#speaker-linus-pauling[open]") do
      expect(page).to have_text("Vitamin Rails")
    end
    expect(page).to have_css("#day2", visible: true)
  end

  it "leads from the footer to a 2026 speaker and their talk" do
    visit "/2026"
    within("footer") { click_on "2026 speakers" }

    within("#speaker-grace-hopper") do
      expect(page).to have_text("Engineer")
      click_on "Machine trust"
    end

    within("dialog#speaker-grace-hopper[open]") do
      expect(page).to have_text("Why machine trust matters.")
    end
  end

  it "opens a 2025 talk from its link, on its day" do
    archive = create(:conference, year: 2025, starts_on: Date.new(2025, 11, 19), ends_on: Date.new(2025, 11, 20))
    create(:conference_day, conference: archive)
    create(:conference_day, conference: archive, date: archive.ends_on)
    block = create(:schedule_block, conference: archive, track: "main", starts_at: ActiveSupport::TimeZone[archive.time_zone].parse("2025-11-20 9:00"))
    talk = create(:talk, event: nil, conference: archive, slug: "reaction-view", title: "Herb to ReActionView")
    create(:talk_speaker, talk:, person: create(:person, name: "Marco Roth"))
    create(:schedule_block_slot, schedule_block: block, talk:)

    visit "/schedule-2025#reaction-view"

    within("dialog#talk-reaction-view[open]") do
      expect(page).to have_css("h2", text: "Marco Roth")
    end
    expect(page).to have_css("#day2", visible: true)

    send_keys :escape

    expect(page).to have_no_css("dialog[open]")
    expect(page).to have_current_path(%r{/schedule-2025\z}, url: true)
  end

  it "shows the photo of each speaker beside a talk with no pixel sprite" do
    archive = create(:conference, year: 2025, starts_on: Date.new(2025, 11, 19), ends_on: Date.new(2025, 11, 20))
    create(:conference_day, conference: archive, date: archive.starts_on)
    block = create(:schedule_block, conference: archive, track: "main", starts_at: ActiveSupport::TimeZone[archive.time_zone].parse("2025-11-19 9:00"))
    photographed = create(:talk, event: nil, conference: archive, title: "Derailing Our Application")
    create_list(:talk_speaker, 2, talk: photographed).each { it.update!(person: create(:person, :with_photo)) }
    drawn = create(:talk, event: nil, conference: archive, title: "Play with your code")
    create(:talk_speaker, :with_sprite, talk: drawn, person: create(:person, :with_photo))
    [photographed, drawn].each_with_index { |talk, position| create(:schedule_block_slot, schedule_block: block, talk:, position:) }

    visit "/schedule-2025"

    within("li li", text: "Derailing Our Application") { expect(page).to have_css("img", count: 2) }
    within("li li", text: "Play with your code") { expect(page).to have_css("img", count: 1) }
  end
end
