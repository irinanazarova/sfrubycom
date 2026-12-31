require "rails_helper"

describe Job::Shortlist do
  subject(:shortlist) { described_class.new(Job.listed.newest_first.to_a) }

  let_it_be(:gusto) { create(:company) }
  let_it_be(:older) { create(:job, posted_on: Date.new(2026, 11, 1)) }
  let_it_be(:gusto_newest) { create(:job, company: gusto, posted_on: Date.new(2026, 12, 2)) }
  let_it_be(:gusto_second) { create(:job, company: gusto, posted_on: Date.new(2026, 12, 1)) }
  let_it_be(:new_grad) { create(:job, company: gusto, title: "New Grad Engineer", posted_on: Date.new(2026, 12, 3)) }

  describe "#experienced" do
    it "lists the newest role of each company, without the entry-level ones" do
      expect(shortlist.experienced).to eq([gusto_newest, older])
    end

    it "stops at the size of the list" do
      stub_const("Job::Shortlist::JOBS_PER_LIST", 1)

      expect(shortlist.experienced).to eq([gusto_newest])
    end
  end

  describe "#entry_level" do
    it { expect(shortlist.entry_level).to eq([new_grad]) }
  end

  describe "#roles_count" do
    it { expect(shortlist.roles_count).to eq(4) }
  end

  describe "#companies_count" do
    it { expect(shortlist.companies_count).to eq(2) }
  end

  describe "#any?" do
    it "is false without jobs" do
      expect(shortlist).to be_any
      expect(described_class.new([])).not_to be_any
    end
  end
end
