require "rails_helper"

describe Job::Skyline do
  subject(:skyline) { described_class.new(Job.listed.includes(:company)) }

  let_it_be(:chime) { create(:company, name: "Chime", slug: "chime") }
  let_it_be(:binti) { create(:company, name: "binti", slug: "binti") }
  let_it_be(:avo) { create(:company, name: "Avo", slug: "avo") }

  before_all do
    create(:job, company: chime, title: "Senior Engineer")
    create(:job, company: chime, title: "New Grad Engineer")
    create(:job, company: binti)
    create(:job, company: avo)
    create(:job, :held, company: avo)
  end

  describe "#buildings" do
    it "makes a building of each hiring company, the one with the most roles first, then by name" do
      expect(skyline.buildings.map(&:to_h)).to eq([
        {company_slug: "chime", company_name: "Chime", roles_count: 2, entry_level_roles_count: 1},
        {company_slug: "avo", company_name: "Avo", roles_count: 1, entry_level_roles_count: 0},
        {company_slug: "binti", company_name: "binti", roles_count: 1, entry_level_roles_count: 0}
      ])
    end
  end

  describe "#roles_count" do
    it { expect(skyline.roles_count).to eq(4) }
  end

  describe "#companies_count" do
    it { expect(skyline.companies_count).to eq(3) }
  end

  describe "#any?" do
    it "is false without jobs" do
      expect(skyline).to be_any
      expect(described_class.new([])).not_to be_any
    end
  end
end
