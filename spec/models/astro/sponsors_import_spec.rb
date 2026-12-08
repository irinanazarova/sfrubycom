require "rails_helper"

describe Astro::SponsorsImport do
  subject(:import) { described_class.new(astro:) }

  let(:astro) { AstroData.new(root: Rails.root.join("spec/fixtures/astro")) }
  let!(:conference_2026) { create(:conference, year: 2026) }
  let!(:conference_2027) { create(:conference, year: 2027) }

  it "imports the tiers of 2026 and 2027; a tier is on the job board by its name in 2026 and by its benefits in 2027" do
    import.call

    expect(conference_2026.sponsor_tiers.map { [it.name, it.job_board] }).to eq([["Pickaxe Sponsor", true], ["Community Sponsor", false]])
    expect(conference_2027.sponsor_tiers.map { [it.name, it.job_board] }).to eq([["Ruby tier", true], ["Community tier", false]])
    expect(Company.job_board_sponsors.pluck(:name)).to contain_exactly("Buildkite", "Typesense")
  end

  it "finds a sponsor that another import created and gives it the sponsor's logo" do
    buildkite = create(:company, slug: "buildkite", name: "Buildkite")

    import.call

    expect(buildkite.reload.sponsorships.sole.sponsor_tier.name).to eq("Pickaxe Sponsor")
    expect(buildkite.logo).to be_attached
  end

  it "can run again" do
    import.call

    expect { import.call }.not_to change { [SponsorTier.count, Sponsorship.count, Company.count] }
  end
end
