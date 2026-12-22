require "rails_helper"

describe Astro::JobsImport do
  subject(:import) { described_class.new(astro:) }

  let(:astro) { AstroData.new(root: Rails.root.join("spec/fixtures/astro")) }
  let!(:unicorn) { create(:company, slug: "unicorn-co", name: "Unicorn Co") }

  it "names a job's company after the sponsor or startup record it points at, with the industry and stage of the company" do
    import.call

    expect(Job.find_by!(slug: "staff-engineer-planetscale").company).to have_attributes(name: "PlanetScale", industry: "Infrastructure / Data", growth_stage: "growth")
    expect(Job.find_by!(slug: "engineer-unicorn").company).to have_attributes(id: unicorn.id, industry: "Fintech")
  end

  it "keeps the industry and stage that an organizer set" do
    unicorn.update!(industry: "Payments", growth_stage: "large")

    import.call

    expect(unicorn.reload).to have_attributes(industry: "Payments", growth_stage: "large")
  end

  it "keeps the terms of a job and the logo of a company that only the job board knows" do
    import.call

    hudu = Company.find_by!(slug: "hudu")
    expect(Job.find_by!(slug: "rails-engineer-hudu")).to have_attributes(company: hudu, title: "Full Stack Rails Engineer", salary: "$100K - $120K",
      chips: ["Fullstack", "Hotwire"], posted_on: Date.new(2026, 11, 18), entry_level: false, featured: true)
    expect(hudu.logo).to be_attached
  end

  it "imports the commented roles: the held ones with their company and the archived ones with the reason and the audit date" do
    import.call

    expect(Job.find_by!(url: "https://jobs.example.com/fleetio/11")).to have_attributes(status: "held", slug: "senior-product-engineer-parts-fleetio",
      title: "Senior Product Engineer, Parts", company: Company.find_by!(name: "Fleetio"), hold_reason: "Series D, $450M",
      description: "remote US; Rails and Postgres")
    expect(Job.find_by!(url: "https://jobs.example.com/neuralink/12")).to have_attributes(status: "held", title: "SWE, Robot Manufacturing",
      hold_reason: "Series E")
    expect(Job.find_by!(url: "https://jobs.example.com/fin/10")).to have_attributes(status: "archived", title: "Senior Product Engineer, Dublin",
      archive_reason: "Outside the board's scope: Outside the US")
    expect(Job.find_by!(slug: "engineer-gusto")).to have_attributes(status: "archived", posted_on: Date.new(2026, 10, 25),
      archived_at: Time.zone.local(2026, 11, 3), archive_reason: "Gusto — both roles are 404s on Greenhouse.", company: Company.find_by!(name: "Gusto"))
    expect(Job.find_by!(slug: "fullstack-engineer-reset")).to have_attributes(status: "archived", title: "Full Stack Engineer",
      description: "Builds earned-wage access.", archived_at: Time.zone.local(2026, 9, 4), archive_reason: "Ashby board is empty")
    expect(Job.find_by!(slug: "engineer-patch")).to have_attributes(status: "archived", url: "https://jobs.example.com/patch/16")
  end

  it "keeps a live job over a commented role with its slug or its URL" do
    import.call

    expect(Job.find_by!(slug: "staff-engineer-planetscale")).to have_attributes(status: "live", url: "https://jobs.example.com/planetscale/1")
    expect(Job.where(url: "https://jobs.example.com/planetscale/1").count).to eq(1)
    expect(Job.exists?(url: "https://jobs.example.com/planetscale/17")).to be(false)
  end

  it "deletes a job that left the board" do
    gone = create(:job)

    import.call

    expect(Job.exists?(gone.id)).to be(false)
  end

  it "keeps a job that waits for review, which the file does not know" do
    proposed = create(:job, :pending_review)

    import.call

    expect(Job.exists?(proposed.id)).to be(true)
  end

  it "can run again" do
    import.call

    expect { import.call }.not_to change { [Job.count, Company.count] }
  end
end
