require "rails_helper"

describe Astro::SponsorsImport do
  subject(:import) { described_class.new(astro:) }

  let(:astro) { AstroData.new(root: Rails.root.join("spec/fixtures/astro")) }
  let!(:conference_2025) { create(:conference, year: 2025) }
  let!(:conference_2026) { create(:conference, year: 2026) }
  let!(:conference_2027) { create(:conference, year: 2027) }

  it "imports the tiers of 2026 and 2027; a tier is on the job board by its name in 2026 and by its benefits in 2027" do
    import.call

    expect(conference_2026.sponsor_tiers.map { [it.name, it.job_board] }).to eq([["Organizers", false], ["Pickaxe Sponsor", true], ["Community Sponsor", false]])
    expect(conference_2027.sponsor_tiers.map { [it.name, it.job_board] }).to eq([["Ruby tier", true], ["Community tier", false]])
    expect(Company.job_board_sponsors.pluck(:name)).to contain_exactly("Buildkite", "Typesense")
  end

  it "deletes the tiers that left the files" do
    gone = create(:sponsor_tier, conference: conference_2027, name: "Afterparty")

    import.call

    expect(SponsorTier.exists?(gone.id)).to be(false)
  end

  it "imports how the 2026 wall shows each tier and the logos that are wide or tall" do
    import.call

    expect(conference_2026.sponsor_tiers.map { [it.organizers, it.logo_size, it.heading_tone, it.shares_row] })
      .to eq([[true, "xl", "accent", true], [false, "xl", "accent", true], [false, "md", "community", false]])
    expect(Company.where.not(logo_shape: nil).pluck(:name, :logo_shape)).to contain_exactly(["Evil Martians", "tall"], ["Buildkite", "wide"])
  end

  it "stops at a 2026 tier without a size, so a new tier never shows at a default size" do
    tiers = astro.read("src/data/sponsors.js", export: "conference2026SponsorTiers")
    allow(astro).to receive(:read).and_call_original
    allow(astro).to receive(:read).with("src/data/sponsors.js", export: "conference2026SponsorTiers").and_return(tiers.map { it.except("size") })

    expect { import.call }.to raise_error(KeyError, /size/)
  end

  it "keeps a logo shape that an organizer chose" do
    buildkite = create(:company, slug: "buildkite", name: "Buildkite", logo_shape: "tall")

    import.call

    expect(buildkite.reload.logo_shape).to eq("tall")
  end

  it "imports the 2025 sponsors by tier, and fixes the 2025 Intercom record named Avo" do
    import.call

    expect(conference_2025.sponsor_tiers.map { [it.name, it.job_board, it.companies.map(&:name)] })
      .to eq([["Pickaxe ⛏️", false, ["PlanetScale", "Chime"]], ["Ruby", false, ["Intercom"]]])
  end

  it "imports the 2026 and 2027 packages with their prices and benefits, and deletes the ones that left the file" do
    gone = create(:sponsor_package, conference: conference_2026)

    import.call

    expect(conference_2026.sponsor_packages.map { it.slice(:name, :emoji, :price_usd, :payment_url, :summary, :badge, :featured, :benefits).values }).to eq([
      ["Pickaxe tier", "⛏️", 20_000, "https://buy.stripe.com/pickaxe", "Maximum visibility", "Most visibility", true, ["Premium exhibition space", "Up to 10 conference tickets"]],
      ["Afterparty", nil, nil, nil, "Exclusive branding", nil, false, ["Exclusive branding at the afterparty"]]
    ])
    expect(conference_2027.sponsor_packages.pluck(:name, :price_usd, :price_label, :contact_label)).to eq([["Ruby tier", 10_000, nil, nil], ["Community tier", nil, "With Ruby", "Ask about hosting"]])
    expect(SponsorPackage.exists?(gone.id)).to be(false)
  end

  it "imports the 2025 packages with their availability, an emoji apart from the name, and no list price for a special one" do
    import.call

    expect(conference_2025.sponsor_packages.pluck(:name, :emoji, :price_usd, :payment_url, :slots, :slots_claimed, :on_sale)).to eq([
      ["Emerald", nil, 3_000, "https://buy.stripe.com/emerald", 18, 14, true],
      ["Pickaxe", "⛏️", 15_000, nil, 5, 3, false],
      ["Reception", nil, nil, nil, 1, 1, false]
    ])
  end

  it "stops at a package price that is neither dollars nor Special" do
    packages = astro.read("src/data/sponsor-tiers-2026.js", export: "sponsorTiers2026")
    allow(astro).to receive(:read).and_call_original
    allow(astro).to receive(:read).with("src/data/sponsor-tiers-2026.js", export: "sponsorTiers2026").and_return(packages.map { it.merge("price" => "20,000") })

    expect { import.call }.to raise_error(ArgumentError, /20,000/)
  end

  it "finds a sponsor that another import created and gives it the sponsor's logo" do
    buildkite = create(:company, slug: "buildkite", name: "Buildkite")

    import.call

    expect(buildkite.reload.sponsorships.sole.sponsor_tier.name).to eq("Pickaxe Sponsor")
    expect(buildkite.logo).to be_attached
  end

  it "gives a sponsor its logo for a dark background, and the organizers the logo of the Astro ticker" do
    import.call

    expect(Company.find_by!(name: "Buildkite").logo_on_dark.filename.to_s).to eq("startup_vector.png")
    expect(Company.find_by!(name: "Evil Martians").logo_on_dark.filename.to_s).to eq("logo_evilmartians_horizontal.png")
    expect(Company.find_by!(name: "Ruby Central").logo_on_dark).not_to be_attached
  end

  it "can run again" do
    import.call

    expect { import.call }.not_to change { [SponsorTier.count, Sponsorship.count, SponsorPackage.count, Company.count] }
  end
end
