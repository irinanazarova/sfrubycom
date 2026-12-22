require "rails_helper"

describe Astro::HostsImport do
  subject(:import) { described_class.new(astro:) }

  let(:astro) { AstroData.new(root: Rails.root.join("spec/fixtures/astro")) }

  it "gives every host a profile and its open source projects in order" do
    import.call

    railsco = Company.find_by!(slug: "railsco")
    expect(railsco.host_profile).to have_attributes(summary: "Payroll for small teams.", ruby_source_label: "Rails Co engineering")
    expect(railsco.open_source_projects.map(&:name)).to eq(%w[paygem benefits])
    expect(railsco).to have_attributes(founded_year: 2011, url: "https://railsco.example.com", description: "Payroll for small teams.")
    expect(railsco.logo).to be_attached
  end

  it "gives the organizers no host profile, since they host no meetups" do
    martians = create(:company, slug: "evilmartians", name: "Evil Martians")
    martians.create_host_profile!(summary: "Organizes SF Ruby.")

    import.call

    expect(martians.reload.host_profile).to be_nil
  end

  it "turns an SVG logo into a PNG, so it can be resized" do
    import.call

    expect(Company.find_by!(slug: "sdkco").logo).to have_attributes(attached?: true, filename: ActiveStorage::Filename.new("startup_vector.png"))
  end

  it "leaves the Ruby product mark to the startups list, so a host built with Rails is not listed as a startup" do
    listed = create(:company, slug: "sdkco", name: "SDK Co", ruby_product: true)

    import.call

    expect(Company.find_by!(slug: "railsco")).not_to be_ruby_product
    expect(listed.reload).to be_ruby_product
  end

  it "finds a company another source created, and keeps the facts it already has" do
    unicorn = create(:company, slug: "unicorn-co", name: "Unicorn Co", url: "https://unicorn.example.com", founded_year: 2017)

    import.call

    expect(unicorn.reload).to have_attributes(url: "https://unicorn.example.com", founded_year: 2017)
    expect(unicorn.host_profile.summary).to eq("Also hosts meetups.")
  end

  it "runs again without duplicates, dropping a project the source no longer lists" do
    import.call
    Company.find_by!(slug: "railsco").open_source_projects.create!(name: "retired", url: "https://github.com/railsco/retired")

    expect { import.call }.not_to change(HostProfile, :count)
    expect(Company.find_by!(slug: "railsco").open_source_projects.map(&:name)).to eq(%w[paygem benefits])
  end
end
