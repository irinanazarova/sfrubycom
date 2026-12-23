require "system_helper"

describe "Jobs of a recruiter" do
  let(:recruiter) { create(:recruiter) }

  before { create(:user, :admin) }

  it "can be corrected when we know the posting already and refuse the form" do
    company = recruiter.company
    create(:job, :pending_review, company:, url: "https://#{company.domains.first.domain}/jobs/1")
    sign_in_as(recruiter.user)
    visit "/recruiting/jobs/new"
    choose "Required"
    fill_in "Link to the posting", with: "https://#{company.domains.first.domain}/jobs/1"
    fill_in "Title", with: "Rails Engineer"
    fill_in "Location", with: "Oakland, CA"
    fill_in "What the person will do", with: "Build payroll."
    fill_in "Tracking tags", with: "utm source"
    click_on "Add the job"

    expect(page).to have_css("input[name='job[tracking_query]'][aria-invalid='true']")

    fill_in "Tracking tags", with: "utm_source=ruby"
    click_on "Add the job"

    expect(page).to have_text("The job is on the board")
  end

  it "go on the board, change and leave it" do
    sign_in_as(recruiter.user)
    visit "/recruiting/jobs"
    click_on "Add a job"
    choose "Strongly preferred"
    fill_in "Link to the posting", with: "https://#{recruiter.company.domains.first.domain}/jobs/1"
    fill_in "Title", with: "Rails Engineer"
    fill_in "Location", with: "Oakland, CA"
    fill_in "What the person will do", with: "Build payroll."
    click_on "Add the job"

    expect(page).to have_text("The job is on the board")

    click_on "Change"
    fill_in "Title", with: "Senior Rails Engineer"
    click_on "Save"

    expect(page).to have_text("Senior Rails Engineer")

    click_on "Remove"

    expect(page).to have_text("The job is off the board")
    expect(page).to have_no_text("Senior Rails Engineer")
  end
end
