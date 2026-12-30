require "rails_helper"

describe ScheduleHelper do
  let(:conference) { build(:conference) }
  let(:pacific) { ActiveSupport::TimeZone[conference.time_zone] }

  describe "#schedule_event_link_label" do
    it "invites to an event on Luma until the event is over" do
      party = build(:schedule_block, url: "https://luma.com/party", ends_at: 1.hour.from_now)

      expect(helper.schedule_event_link_label(party)).to eq("RSVP on Luma")

      travel_to(2.hours.from_now) { expect(helper.schedule_event_link_label(party)).to eq("See on Luma") }
    end

    it "names the details of an event elsewhere" do
      expect(helper.schedule_event_link_label(build(:schedule_block, url: "https://example.com"))).to eq("Details")
    end
  end

  describe "#conference_time" do
    it "shows the time in the conference time zone" do
      expect(helper.conference_time(Time.utc(2026, 11, 10, 18, 5), conference)).to eq("10:05 am")
    end
  end

  describe "#conference_dates" do
    it "names the month once when the conference stays in one month" do
      expect(helper.conference_dates(build(:conference, starts_on: Date.new(2026, 11, 10), ends_on: Date.new(2026, 11, 12)))).to eq("Nov 10-12, 2026")
      expect(helper.conference_dates(build(:conference, starts_on: Date.new(2026, 10, 31), ends_on: Date.new(2026, 11, 1)))).to eq("Oct 31-Nov 1, 2026")
    end

    it "names the day once when the conference is one day" do
      expect(helper.conference_dates(build(:conference, starts_on: Date.new(2027, 9, 9), ends_on: Date.new(2027, 9, 9)))).to eq("Sep 9, 2027")
    end
  end

  describe "#talk_sheet_id" do
    it "names a sheet by the first speaker, or by the talk when it is per talk or has no speaker" do
      talk = build(:talk, slug: "machine-trust", speakers: [build(:talk_speaker, person: build(:person, slug: "cj-avilla"))])

      expect(helper.talk_sheet_id(talk, sheet_per: :speaker)).to eq("speaker-cj-avilla")
      expect(helper.talk_sheet_deep_link(talk, sheet_per: :speaker)).to eq("speaker=cj-avilla")
      expect(helper.talk_sheet_id(talk, sheet_per: :talk)).to eq("talk-machine-trust")
      expect(helper.talk_sheet_id(build(:talk, slug: "tba"), sheet_per: :speaker)).to eq("talk-tba")
      expect(helper.talk_sheet_deep_link(build(:talk, slug: "tba"), sheet_per: :speaker)).to eq("#tba")
    end
  end

  describe "#archived_talk_path" do
    it "opens the sheet of the talk: by its slug in 2025, by its first speaker since 2026" do
      speakers = %w[cj-avilla marco-roth].map { build(:talk_speaker, person: build(:person, slug: it)) }
      panels = [2025, 2026].map { build(:talk, slug: "panel", event: nil, conference: build(:conference, year: it), speakers:) }

      expect(panels.map { helper.archived_talk_path(it) }).to eq(["/schedule-2025#panel", "/2026?speaker=cj-avilla"])
    end
  end

  describe "#conference_time_range" do
    it "names the half of the day once when both ends share it" do
      expect(helper.conference_time_range(pacific.parse("2026-11-10 10:05"), pacific.parse("2026-11-10 11:55"), conference)).to eq("10:05-11:55 am")
    end

    it "names both halves when the range crosses noon" do
      expect(helper.conference_time_range(pacific.parse("2026-11-10 11:35"), pacific.parse("2026-11-10 13:15"), conference)).to eq("11:35 am-1:15 pm")
    end
  end
end
