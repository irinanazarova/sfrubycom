require "rails_helper"

describe Company do
  it "turns an Astro id into a slug" do
    expect(build(:company, slug: " Bolt_New ").slug).to eq("bolt-new")
  end

  it "is a unicorn from a $1B valuation" do
    expect(build(:company, valuation_usd: 999_000_000)).not_to be_unicorn
    expect(build(:company, valuation_usd: 1_000_000_000)).to be_unicorn
    expect(build(:company, valuation_usd: nil)).not_to be_unicorn
  end

  it "lists the startups with a demo first, the rest in the order they were added" do
    first = create(:company, :startup)
    with_demo = create(:company, :startup, demo_youtube_id: "lsYyTPKoHEM")
    last = create(:company, :startup)
    create(:company)

    expect(Company.startups.demos_first).to eq([with_demo, first, last])
  end

  it "takes a logo only in a format it can resize" do
    company = build(:company)
    company.startup_logo.attach(io: StringIO.new("<svg xmlns='http://www.w3.org/2000/svg'/>"), filename: "logo.svg", content_type: "image/svg+xml")

    expect(company).not_to be_valid
    expect(company.errors).to be_added(:startup_logo, :not_resizable)
  end
end
