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

  it "shows one company's roles from a link, and the chip takes the filter off" do
    visit "/jobs?company=#{hudu.slug}"

    expect(page).to have_text("Showing 1 of 2 roles")
    expect(page).to have_no_css("h3", text: "Staff Engineer, Payroll")

    find("a[aria-label='Remove the filter Hudu']").click

    expect(page).to have_text("Showing 2 of 2 roles")
    expect(page).to have_css("h3", text: "Staff Engineer, Payroll")
    expect(page).to have_current_path("/jobs")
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

  it "marks only the open page in the menu, and counts the clicks of members only" do
    visit "/jobs"

    expect(page).to have_css("#bottom-nav a[aria-current='page']", count: 1, visible: :all)
    expect(page).to have_no_css("a[aria-current='null']", visible: :all)
    expect(page).to have_no_css("[data-record-click]:not([data-record-click=''])", visible: :all)

    page.execute_script(<<~JS)
      window.requests = []
      window.fetch = (url) => { window.requests.push(url); return Promise.resolve() }
      document.addEventListener("click", (event) => event.preventDefault())
    JS
    find(".apply", match: :first).click
    expect(page.evaluate_script("window.requests")).to be_empty

    sign_in_as(create(:user))
    visit "/jobs"

    expect(page).to have_css("[data-record-click$='/apply_clicks']", visible: :all)
  end

  it "features the entry-level role of a sponsor" do
    create(:job, company: hudu, title: "Software Engineer, New Grad")
    create(:sponsorship, company: hudu)

    visit "/jobs"

    within("article", text: "Software Engineer, New Grad") { expect(page).to have_text("ENTRY LEVEL").and have_text("FEATURED") }
  end

  it "marks a job as applied and sets up an alert" do
    user = create(:user)
    sign_in_as(user)
    visit "/jobs"

    within("article##{remote_job.slug}") do
      click_on "I applied"

      expect(page).to have_button("Applied")

      window_opened_by { click_on "Apply" }.close
    end

    within("aside") { click_on "Remote 1" }
    click_on "Email me new jobs like these"

    expect(page).to have_text("You get new jobs like these by email")

    click_on "Your alerts"

    expect(page).to have_css("h1", text: "Your jobs")
    expect(page).to have_link("Full Stack Rails Engineer")

    click_on "Remove Full Stack Rails Engineer"

    expect(page).to have_no_link("Full Stack Rails Engineer")

    click_on "Turn off"

    expect(page).to have_text("The alert is off")
    expect(user.job_alerts).to be_empty
    expect(user.product_events.where(name: "apply_click").sole.subject).to eq(remote_job)
  end
end
