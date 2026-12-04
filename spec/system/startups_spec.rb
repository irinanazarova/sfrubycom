require "system_helper"

describe "Startups" do
  let_it_be(:company) do
    create(:company, :startup, :with_logo, name: "Bolt.new", slug: "bolt-new", url: "https://bolt.new",
      funding: "$135M total", funding_url: "https://news.example.com/funding", valuation_usd: 700_000_000,
      yc: true, news: "Launched on AWS Marketplace")
  end
  let_it_be(:unlisted) { create(:company, name: "Not A Startup") }

  it "lists the startups with their numbers and opens the details of one" do
    visit "/startups"

    within(".hero") { expect(page).to have_text("Startups\n1").and have_text("YC Backed\n1").and have_text("Unicorns\n0") }
    expect(page).to have_no_text("Not A Startup")

    click_on "Bolt.new"

    within("dialog#startup-bolt-new") do
      expect(page).to have_css("h2", text: "Bolt.new")
      expect(page).to have_link("$135M total", href: "https://news.example.com/funding")
      expect(page).to have_text("$700M")
      expect(page).to have_text("Launched on AWS Marketplace")
    end

    send_keys :escape

    expect(page).to have_no_css("dialog[open]")
  end
end
