require "rails_helper"

describe Proposal do
  let(:proposal) { build(:proposal) }

  describe "dates" do
    it "takes an upcoming meetup, a later month, or both" do
      meetup = create(:event, starts_at: 3.weeks.from_now)

      expect(proposal).to be_valid
      expect(build(:proposal, open_to_later_dates: false, events: [meetup])).to be_valid
      expect(build(:proposal, open_to_later_dates: false)).to be_invalid
    end

    it "refuses a meetup that started and an event that is no meetup" do
      past = create(:event, starts_at: 1.hour.ago)
      party = create(:event, starts_at: 3.weeks.from_now, kind: "social")

      expect(build(:proposal, events: [past])).to be_invalid
      expect(build(:proposal, events: [party])).to be_invalid
    end

    it "keeps a date that has passed when the rest is edited" do
      meetup = create(:event, starts_at: 1.week.from_now)
      proposal.update!(events: [meetup])
      travel 2.weeks

      expect(proposal.revise(title: "New title", event_ids: [meetup.id])).to be_truthy
    end
  end

  describe "#links_text=" do
    it "takes links the way people write them" do
      proposal.links_text = "github.com/ada/engine, https://engine.example.com\n"

      expect(proposal.links).to eq(%w[https://github.com/ada/engine https://engine.example.com])
      expect(proposal).to be_valid
    end

    it "refuses a word that is no site" do
      proposal.links_text = "ada"

      expect(proposal).to be_invalid
    end
  end

  describe "#revise" do
    before { proposal.save! }

    it "leaves the dates as they were when another field is wrong" do
      meetup = create(:event, starts_at: 1.week.from_now)

      expect(proposal.revise(title: "", event_ids: [meetup.id])).to be_falsey
      expect(described_class.find(proposal.id).events).to be_empty
    end

    it "does not touch a withdrawn proposal" do
      proposal.withdraw

      expect(proposal.revise(title: "New title")).to be_falsey
      expect(proposal.reload.title).to eq("Three minutes of CI")
    end
  end

  describe "#withdraw" do
    it "keeps the time of the first withdrawal" do
      proposal.save!
      proposal.withdraw(at: 1.day.ago)

      expect { proposal.withdraw }.not_to change { proposal.reload.withdrawn_at }
    end
  end
end
