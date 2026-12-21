require "rails_helper"

describe Talk do
  it "shows the CFP title once the speaker published one, and the placeholder until then" do
    talk = build(:talk, title: "Placeholder from the schedule")

    expect(talk.display_title).to eq("Placeholder from the schedule")
    talk.cfp_title = "TBD"
    expect(talk.display_title).to eq("Placeholder from the schedule")
    talk.cfp_title = "Multiplayer Rails"
    expect(talk.display_title).to eq("Multiplayer Rails")
  end

  it "shows the CFP abstract once the speaker published one, and the description until then" do
    talk = build(:talk, description: "From the schedule", cfp_abstract: "TBD")

    expect(talk.display_abstract).to eq("From the schedule")
    talk.cfp_abstract = "How agents earn trust."
    expect(talk.display_abstract).to eq("How agents earn trust.")
  end

  it "belongs to a conference or an event" do
    talk = build(:talk, event: nil)

    expect(talk).not_to be_valid
    expect(talk.errors[:base]).to include("A talk belongs to a conference or an event")
  end
end
