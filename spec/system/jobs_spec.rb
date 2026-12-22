require "system_helper"

describe "Jobs" do
  let_it_be(:hudu) { create(:company, name: "Hudu", industry: "Enterprise SaaS") }
  let_it_be(:gusto) { create(:company, name: "Gusto", industry: "HR / Payroll") }
  let_it_be(:remote_job) do
    create(:job, company: hudu, title: "Full Stack Rails Engineer", location: "Remote (US)", chips: ["Fullstack", "Hotwire"],
      description: "Lays the foundations for new capabilities.")
  end
  let_it_be(:office_job) { create(:job, company: gusto, title: "Staff Engineer, Payroll", location: "San Francisco, CA") }
  let_it_be(:jobs_off_the_board) do
    [create(:job, :pending_review, company: gusto), create(:job, :held, company: gusto), create(:job, :archived, company: hudu),
      create(:job, company: hudu, gone_from_board_at: Time.zone.local(2026, 12, 21))]
  end

  it "narrows the board with a filter and a search, and shows a role's details" do
    visit "/jobs"

    expect(page).to have_text("Showing 2 of 2 roles")

    within("aside") { click_on "Remote 1" }

    expect(page).to have_text("Showing 1 of 2 roles")
    expect(page).to have_css("h3", text: "Full Stack Rails Engineer")
    expect(page).to have_no_css("h3", text: "Staff Engineer, Payroll")

    within("aside") { click_on "Clear all" }

    expect(page).to have_text("Showing 2 of 2 roles")

    fill_in "q", with: "payroll"

    expect(page).to have_text("Showing 1 of 2 roles")
    expect(page).to have_css("h3", text: "Staff Engineer, Payroll")

    fill_in "q", with: ""

    expect(page).to have_text("Showing 2 of 2 roles")

    within("article##{remote_job.slug}") do
      find("summary").click

      expect(page).to have_text("Lays the foundations for new capabilities.")
      expect(page).to have_link("View full posting", href: remote_job.apply_url)
    end
  end
end
