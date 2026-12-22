require "rails_helper"

describe Astro::ScheduleImport do
  subject(:import) { described_class.new(astro:) }

  let(:astro) { AstroData.new(root: Rails.root.join("spec/fixtures/astro")) }
  let!(:conference_2025) { create(:conference, year: 2025, starts_on: Date.new(2025, 11, 19), ends_on: Date.new(2025, 11, 21)) }
  let!(:conference_2026) { create(:conference, year: 2026, starts_on: Date.new(2026, 11, 10), ends_on: Date.new(2026, 11, 12)) }

  before { Astro::TalksImport.new(astro:).call }

  it "imports the 2026 days with their theme and links, and each block at its Pacific time" do
    import.call

    expect(conference_2026.days.sole).to have_attributes(date: Date.new(2026, 11, 10), theme: "AI-heavy", tagline: "Agents in production.",
      links: [{"label" => "Send an email", "url" => "mailto:hi@sfruby.com"}])
    expect(conference_2026.schedule_blocks.in_stage_order.map { [it.kind, it.title, it.starts_at.in_time_zone(conference_2026.time_zone).strftime("%H:%M")] }).to eq([
      ["doors", "Doors open", "08:00"], ["welcome", "Welcome words", "09:00"], ["keynote", nil, "09:10"], ["talks", nil, "10:05"],
      ["lunch", "Lunch", "11:00"], ["event", "Hack Night", "18:00"]
    ])
    expect(conference_2026.schedule_blocks.find_by!(kind: "welcome").host_name).to eq("Amanda Kinney")
    expect(conference_2026.schedule_blocks.find_by!(kind: "lunch").description).to eq("Coffee bean swap, Lobby. Bring a bag.")
    expect(conference_2026.schedule_blocks.find_by!(kind: "event")).to have_attributes(location: "AngelList", url: "https://luma.com/hacknight")
  end

  it "links the 2026 sessions to their talks, and imports the conversation group" do
    import.call

    talks = conference_2026.schedule_blocks.find_by!(kind: "talks")
    expect(talks).to have_attributes(audience: "small_teams")
    expect(talks.talks.map(&:slug)).to eq(["2026-linus-pauling"])
    expect(talks.conversation_group).to have_attributes(audience: "big_teams", title: "Big teams: agentic coding", host_names: ["Mike Dalton"])
    expect(conference_2026.schedule_blocks.find_by!(kind: "keynote")).to have_attributes(audience: "everyone", talks: [Talk.find_by!(slug: "2026-grace-hopper")])
  end

  it "groups the 2025 slots by time and track, with the event details of a social slot, and a slot with no talk as doors" do
    import.call

    expect(conference_2025.days.map(&:date)).to eq(conference_2025.starts_on.upto(conference_2025.ends_on).to_a)
    expect(conference_2025.schedule_blocks.in_stage_order.map { [it.kind, it.track, it.title, it.talks.map(&:slug)] }).to eq([
      ["doors", "main", "Registration", []], ["talks", "main", nil, ["fast-rails"]], ["talks", "blackbox", nil, ["unicorn_co-demo"]], ["lunch", "main", "Lunch", []], ["event", "main", "Afterparty", []]
    ])
    expect(conference_2025.schedule_blocks.find_by!(kind: "event"))
      .to have_attributes(description: "Drinks after day one.", location: "SF Brewing Co., 2155 Powell St", url: "https://luma.com/afterparty")
  end

  it "deletes the blocks that left the files, and runs again without duplicates" do
    gone = create(:schedule_block, :pause, conference: conference_2026, starts_at: Time.zone.parse("2026-11-12 20:00 UTC"))

    import.call

    expect(ScheduleBlock.exists?(gone.id)).to be(false)
    expect { import.call }.not_to change { [ScheduleBlock.count, ScheduleBlock::Slot.count, ConversationGroup.count, Conference::Day.count] }
  end
end
