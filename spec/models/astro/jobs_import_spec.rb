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

  it "deletes a job that left the board" do
    gone = create(:job)

    import.call

    expect(Job.exists?(gone.id)).to be(false)
  end

  it "can run again" do
    import.call

    expect { import.call }.not_to change { [Job.count, Company.count] }
  end
end
