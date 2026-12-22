require "rails_helper"

describe Event::LumaSync do
  subject(:sync) { described_class.new(client:) }

  let(:client) { instance_double(Luma::Client, events: luma_events) }
  let(:luma_events) do
    [
      luma_event("evt-1", "SF Ruby Meetup, May @ Checkr", "2026-05-23T01:00:00.000Z", venue: "Checkr Inc"),
      luma_event("evt-2", "SF Ruby 2026 Wrapped with Mux", "2026-11-13T02:00:00.000Z", venue: "MUX HQ"),
      luma_event("evt-3", "AI and Writing in the Park", "2026-11-12T20:00:00.000Z", venue: "Salesforce Park"),
      luma_event("evt-6", "Rails Girls 2026 @ Mux HQ", "2026-11-12T17:00:00.000Z"),
      luma_event("evt-4", "San Francisco Ruby Conference", "2026-11-10T16:00:00.000Z", url: "https://luma.com/sfrubyconf2026")
    ]
  end
  let!(:conference) { create(:conference, year: 2026, starts_on: Date.new(2026, 11, 10), ends_on: Date.new(2026, 11, 12), luma_url: "https://luma.com/sfrubyconf2026") }
  let!(:checkr) { create(:company, slug: "checkr", name: "Checkr") }
  let!(:mux) { create(:company, slug: "mux", name: "Mux") }

  def luma_event(api_id, name, start_at, venue: nil, url: "https://luma.com/#{api_id}")
    {"api_id" => api_id, "name" => name, "start_at" => start_at, "end_at" => (Time.zone.parse(start_at) + 3.hours).iso8601,
     "timezone" => "America/Los_Angeles", "url" => url, "geo_address_json" => {"description" => venue, "full_address" => "1 Market St"}}
  end

  it "creates an event for each Luma event, skipping the conferences themselves" do
    sync.call

    expect(Event.pluck(:luma_id)).to contain_exactly("evt-1", "evt-2", "evt-3", "evt-6")
  end

  it "keeps the Luma id of a conference, for its check-ins" do
    sync.call

    expect(conference.reload.luma_id).to eq("evt-4")
  end

  it "guesses the host, the kind and the conference of a new event" do
    sync.call

    expect(Event.find_by!(luma_id: "evt-1")).to have_attributes(host_company: checkr, kind: "meetup", conference: nil)
    expect(Event.find_by!(luma_id: "evt-2")).to have_attributes(host_company: mux, kind: "social", conference:)
    expect(Event.find_by!(luma_id: "evt-3")).to have_attributes(host_company: nil, kind: "community", conference:)
    expect(Event.find_by!(luma_id: "evt-6")).to have_attributes(host_company: mux, kind: "workshop")
  end

  it "reads the Pacific date for the conference, not the UTC one" do
    sync.call

    expect(Event.find_by!(luma_id: "evt-2").local_date).to eq(Date.new(2026, 11, 12))
  end

  it "fills a host that was blank once the company exists" do
    luma_events << luma_event("evt-5", "SF Ruby Afterparty by GitButler", "2025-11-21T03:00:00.000Z")
    sync.call
    gitbutler = create(:company, slug: "gitbutler", name: "GitButler")

    sync.call

    expect(Event.find_by!(luma_id: "evt-5").host_company).to eq(gitbutler)
  end

  it "keeps the cover and the registration state of each event" do
    luma_events.first.merge!("cover_url" => "https://images.lumacdn.com/cover.png", "registration_open" => true, "spots_remaining" => 12)

    sync.call

    expect(Event.find_by!(luma_id: "evt-1")).to have_attributes(cover_url: "https://images.lumacdn.com/cover.png", registration_open: true, spots_remaining: 12)
    expect(Event.find_by!(luma_id: "evt-2")).to have_attributes(cover_url: nil, registration_open: false, spots_remaining: nil)
  end

  it "drops a cover that is not https and counts an overbooked event as full" do
    luma_events.first.merge!("cover_url" => "http://images.lumacdn.com/cover.png", "registration_open" => true, "spots_remaining" => -3)

    sync.call

    expect(Event.find_by!(luma_id: "evt-1")).to have_attributes(cover_url: nil, spots_remaining: 0)
  end

  {"end_at" => nil, "start_at" => nil, "name" => nil, "timezone" => "Pacific/Nowhere"}.each do |field, unreadable_value|
    it "skips an event with an unreadable #{field}, and goes on to the next one" do
      luma_events.first[field] = unreadable_value

      sync.call

      expect(Event.pluck(:luma_id)).to contain_exactly("evt-2", "evt-3", "evt-6")
    end
  end

  it "logs the event it skips, and goes on when an entry has no event" do
    luma_events.first["end_at"] = nil
    luma_events.unshift(nil, "unreadable")
    allow(Rails.logger).to receive(:error)

    expect(sync.call.size).to eq(3)
    expect(Rails.logger).to have_received(:error).with(/Handled ActiveRecord::RecordInvalid.*SF Ruby Meetup, May @ Checkr/)
  end

  it "updates what Luma owns and keeps what an organizer set" do
    sync.call
    Event.find_by!(luma_id: "evt-1").update!(host_company: mux, kind: "social", featured: true)
    luma_events.first["name"] = "SF Ruby Meetup, May @ Checkr (moved)"

    sync.call

    expect(Event.find_by!(luma_id: "evt-1")).to have_attributes(
      name: "SF Ruby Meetup, May @ Checkr (moved)", host_company: mux, kind: "social", featured: true
    )
  end
end
