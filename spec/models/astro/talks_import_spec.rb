require "rails_helper"

describe Astro::TalksImport do
  subject(:import) { described_class.new(astro:) }

  let(:astro) { AstroData.new(root: Rails.root.join("spec/fixtures/astro")) }
  let!(:conference_2025) { create(:conference, year: 2025, starts_on: Date.new(2025, 11, 19), ends_on: Date.new(2025, 11, 21)) }
  let!(:conference_2026) { create(:conference, year: 2026, starts_on: Date.new(2026, 11, 10), ends_on: Date.new(2026, 11, 12)) }
  let!(:unicorn) { create(:company, slug: "unicorn-co", name: "Unicorn Co", ruby_product: true) }
  let!(:sentry) { create(:company, slug: "sentry", name: "Sentry") }
  let!(:fin) { create(:company, slug: "fin", name: "Fin") }
  let!(:sentry_meetup) do
    create(:event, kind: "meetup", host_company: sentry, starts_at: Time.zone.parse("2026-02-27 02:00 UTC"), ends_at: Time.zone.parse("2026-02-27 05:00 UTC"))
  end

  it "imports the 2025 program without breaks, a demo tied to its startup" do
    import.call

    demo = Talk.find_by!(slug: "unicorn_co-demo")
    expect(demo).to have_attributes(kind: "demo", company: unicorn, conference: conference_2025)
    expect(demo.speakers.sole).to have_attributes(company: unicorn, role: "CTO")
    expect(Talk.find_by!(slug: "fast-rails").people.map(&:name)).to eq(["Ada Lovelace", "Alan Turing"])
    expect(Talk.exists?(slug: "lunch")).to be(false)
  end

  it "gives a person one record across sources, with a photo" do
    import.call

    ada = Person.find_by!(slug: "ada-lovelace")
    expect(ada.talks.count).to eq(3)
    expect(ada.photo).to be_attached
    expect(ada.socials).to eq(["https://github.com/ada"])
  end

  it "ties a meetup recording's talks to the meetup on the same Pacific date, and reports the ones it cannot place" do
    result = import.call

    talk = Talk.find_by!(slug: "meetup-2026-02-error-budgets")
    expect(talk.event).to eq(sentry_meetup)
    expect(talk.speakers.sole.company).to eq(sentry)
    expect(result.unmatched_recordings).to eq(["meetup-2024-07"])
  end

  it "keeps a meetup recording as a video of its meetup, each talk a chapter at its timestamp" do
    import.call

    video = Video.find_by!(youtube_id: "9-PWz9nbrT8")
    expect(video).to have_attributes(title: "SF Bay Area Ruby Meetup - February 2026", event: sentry_meetup)
    expect(video.chapters.map { [it.talk.title, it.start_second] }).to eq([["Error budgets", 60], ["Announcements", 900], ["Lightning round", nil]])
  end

  it "dates a meetup recording by the meetup, with the summaries of the recording and of each talk, and the talks marked open mic" do
    import.call

    video = Video.find_by!(youtube_id: "9-PWz9nbrT8")
    expect(video).to have_attributes(recorded_on: Date.new(2026, 2, 26), summary: "The February meetup at Sentry.")
    expect(video.chapters.map { [it.summary, it.open_mic] }).to eq([["Grace Hopper spends an error budget.", false], [nil, false], [nil, true]])
  end

  it "drops the chapter of a talk that left the recording" do
    import.call
    video = Video.find_by!(youtube_id: "9-PWz9nbrT8")
    gone = video.chapters.create!(talk: create(:talk, event: sentry_meetup), position: 9)

    import.call

    expect(video.chapters.reload).not_to include(gone)
  end

  it "skips an affiliation that names no company" do
    import.call

    turing = Talk.find_by!(slug: "fast-rails").speakers.find_by!(person: Person.find_by!(slug: "alan-turing"))
    expect(turing.company).to be_nil
  end

  it "imports the 2026 schedule with the speaker's bio and this year's sprite, creating companies it has not seen" do
    import.call

    keynote = Talk.find_by!(slug: "2026-grace-hopper")
    expect(keynote).to have_attributes(kind: "keynote", title: "Compilers for agents", conference: conference_2026)
    expect(keynote.speakers.sole).to have_attributes(company: fin, bio: "Invented the compiler.")
    expect(keynote.speakers.sole.sprite).to be_attached
    expect(Talk.find_by!(slug: "2026-linus-pauling").speakers.sole.company).to eq(unicorn)
  end

  it "takes the 2026 title, abstract, role and share card from the CFP, adds the CFP links to the 2025 ones, and takes a CFP bio only when it says something" do
    import.call

    keynote = Talk.find_by!(slug: "2026-grace-hopper")
    expect(keynote).to have_attributes(cfp_id: "cfpGrace", display_title: "Machine trust", display_abstract: "How agents earn the right to ship.")
    expect(keynote.speakers.sole).to have_attributes(role: "Rear Admiral", bio: "Invented the compiler.")
    expect(keynote.speakers.sole.share_card).to be_attached
    expect(keynote.people.sole.socials).to eq(["https://bsky.app/profile/grace", "https://x.com/grace", "https://github.com/grace"])
    pauling = Talk.find_by!(slug: "2026-linus-pauling")
    expect(pauling.cfp_title).to eq("TBD")
    expect(pauling.speakers.sole).to have_attributes(role: nil, bio: "Won two Nobel prizes, one in chemistry and one for peace.")
  end

  it "runs again without duplicates" do
    import.call

    expect { import.call }.not_to change { [Talk.count, Person.count, Talk::Speaker.count, Company.count, Video.count, Video::Chapter.count] }
  end
end
