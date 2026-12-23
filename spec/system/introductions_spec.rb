require "system_helper"

describe "Introductions" do
  let(:user) { create(:user, :with_profile, name: "Ada Lovelace") }
  let!(:job) { create(:job, title: "Rails Engineer") }

  before { create(:user, :admin) }

  it "go from a job to the organizers, and can be withdrawn" do
    sign_in_as(user)
    visit "/jobs"
    click_on "Introduce me to #{job.company.name}"

    expect(page).to have_text("First, write in your profile what you do")

    user.profile.update!(headline: "Rails engineer since 2010")
    visit "/jobs"
    click_on "Introduce me to #{job.company.name}"
    fill_in "Why this job, in your words", with: "I love payroll"

    expect(page).to have_text("Rails engineer since 2010")

    click_on "Ask for the introduction"

    expect(page).to have_text("Sent! An organizer reads it and writes to you")

    visit "/jobs"

    click_on "You asked us to introduce you"
    click_on "Withdraw"

    expect(page).to have_text("You withdrew it")
    expect(user.introductions.sole).to be_withdrawn
  end
end
