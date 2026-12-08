require "rails_helper"

describe Astro::StartupsImport do
  subject(:import) { described_class.new(astro:) }

  let(:astro) { AstroData.new(root: Rails.root.join("spec/fixtures/astro")) }

  it "imports the startups of the Astro site, without the cancelled ones" do
    import.call

    expect(Company.ruby_products.pluck(:slug)).to contain_exactly("unicorn-co", "vector-labs")
  end

  it "marks the startups that gave a Startups on Rails interview" do
    stub_const("#{described_class}::STARTUPS_ON_RAILS_INTERVIEWS", %w[vector-labs])

    import.call

    expect(Company.where(startups_on_rails_interview: true).pluck(:slug)).to eq(["vector-labs"])
  end

  it "reads the valuation into dollars" do
    import.call

    expect(Company.find_by!(slug: "unicorn-co")).to have_attributes(
      valuation_usd: 1_275_000_000, funding: "$135M total", yc: true, founded_year: 2017
    )
  end

  it "turns an SVG logo into a PNG, because Active Storage resizes no SVG" do
    import.call

    logo = Company.find_by!(slug: "vector-labs").logo
    expect(logo.content_type).to eq("image/png")
    expect(logo).to be_variable
  end

  it "updates the companies on a second run" do
    import.call
    Company.find_by!(slug: "unicorn-co").update!(name: "Renamed")

    expect { import.call }.not_to change(Company, :count)
    expect(Company.find_by!(slug: "unicorn-co").name).to eq("Unicorn Co")
  end

  it "stops on a valuation it cannot read" do
    allow(astro).to receive(:read).and_call_original
    allow(astro).to receive(:read).with("src/data/startups.js", export: "startups")
      .and_return("odd" => {"id" => "odd", "name" => "Odd", "url" => "https://odd.example.com", "logo" => "/startup_unicorn.jpeg", "valuation" => "about a billion"})

    expect { import.call }.to raise_error(ArgumentError, /about a billion/)
  end
end
