require "system_helper"

describe "Meetup recordings" do
  let_it_be(:event) { create(:event, name: "SF Ruby Meetup @ Sentry") }
  let(:description) do
    <<~TEXT
      Four talks on building with coding agents.

      00:00 Intro from Irina Nazarova (Evil Martians) and Charles Yeh (Persona)
      00:26 - 28:10 Chamod Gamage (AngelList): Improving Excel reports
      30:23 Why Rails for a solo builder
      33:08 Mike Dalton (Calendar Vision): How to Turn Images into Events. Slides: https://mikedalton.co/slides.pdf
      39:42 Daniel Farina (Ubicloud) Building a cloud in Ruby and Roda
      1:10:47 Justin Bowen: what's new in Active Agent
      1:35:00 Marco Roth. "The Anatomy of an ERB Rendering Engine"
      1:40:08 Rails AI benchmarks: models skip generators
      1:42:36 Ziggy the Hamster: Weird machines
      1:50:20 Matt Solt: garnet-js — YARV in TypeScript (Preview)
    TEXT
  end

  before do
    create(:talk_speaker, talk: create(:talk), person: create(:person, name: "Ziggy the Hamster"))
    create(:talk_speaker, talk: create(:talk), person: create(:person, name: "Irina Nazarova"), company: create(:company, name: "Evil Martians"))
    sign_in_as(create(:user, :admin))
  end

  it "fills in the talks from the YouTube description and saves them at once" do
    visit "/admin/recordings"
    click_on "SF Ruby Meetup @ Sentry"
    expect(page).to have_css("[data-talk-row]", count: 1)

    fill_in "YouTube link", with: "https://www.youtube.com/watch?v=8YZKBtf2a_w"
    expect(page).to have_css("iframe[src*='embed/8YZKBtf2a_w']")
    paste_youtube_description description

    expect(page).to have_text("Talks added: 8. Lines crossed out: 2. Already in the list: 0.")
    expect(page).to have_css("[data-talk-row]", count: 11)
    expect(page).to have_text("New: Charles Yeh, Persona")
    within("[data-talk-row]:nth-child(8)") { click_on "Keep" }
    click_on "Save"

    expect(page).to have_text("Saved 9 talks")
    expect(event.recording.chapters.map { [Video::Timestamp.format(it.start_second), it.talk.title, it.talk.speakers.map { |speaker| Talk::SpeakerCredit.of(speaker).to_s }] }).to eq([
      ["0:00", "Intro", ["Irina Nazarova (Evil Martians)", "Charles Yeh (Persona)"]],
      ["0:26", "Improving Excel reports", ["Chamod Gamage (AngelList)"]],
      ["33:08", "How to Turn Images into Events", ["Mike Dalton (Calendar Vision)"]],
      ["39:42", "Building a cloud in Ruby and Roda", ["Daniel Farina (Ubicloud)"]],
      ["1:10:47", "What's new in Active Agent", ["Justin Bowen"]],
      ["1:35:00", "The Anatomy of an ERB Rendering Engine", ["Marco Roth"]],
      ["1:40:08", "Rails AI benchmarks: models skip generators", []],
      ["1:42:36", "Weird machines", ["Ziggy the Hamster"]],
      ["1:50:20", "garnet-js — YARV in TypeScript (Preview)", ["Matt Solt"]]
    ])

    paste_youtube_description "33:08 Again\n2:00:00 Noel Rappin (Chime): Ruby 4.0"
    expect(page).to have_text("Talks added: 1. Lines crossed out: 0. Already in the list: 1.")
  end

  it "times a listed talk from the description, and keeps each row after Back" do
    create(:talk, event:, title: "Fast Rails")
    visit "/admin/recordings"
    click_on "SF Ruby Meetup @ Sentry"
    expect(page).to have_text("Add a start time to put this talk in the recording.")
    fill_in "YouTube link", with: "https://youtu.be/8YZKBtf2a_w"
    paste_youtube_description "33:08 Mike Dalton (Calendar Vision): Fast Rails\n40:00 Marco Roth: Herb"
    expect(page).to have_text("Talks added: 1.")

    click_on "All recordings"
    expect(page).to have_css("h1", text: "Meetup recordings")
    page.go_back
    expect(page).to have_css("[data-talk-row]", count: 3)
    all_names = -> { page.evaluate_script("[...document.querySelectorAll('[data-talks] [data-field=title]')].map((it) => it.name)") }
    find("[data-talk-row]:last-child [data-field=title]").send_keys("Third")
    expect(page).to have_css("[data-talk-row]", count: 4)
    expect(all_names.call.uniq.size).to eq(4)
  end

  it "adds a row for each new talk, and saves from the keyboard" do
    create(:video, event:, youtube_id: "meetup00001")
    visit "/admin/recordings/#{event.id}/edit"
    expect(page).to have_css("iframe[src*='embed/meetup00001']")

    find_field("Title").send_keys("First talk", :enter)
    expect(page).to have_css("[data-talk-row]", count: 2)
    page.active_element.send_keys("Second talk", [:control, :enter])

    expect(page).to have_text("Saved 2 talks")
    expect(event.talks.pluck(:title)).to eq(["First talk", "Second talk"])
  end
end
