require "system_helper"

describe "Recruiting" do
  let(:invitation) { create(:invitation, :for_recruiter, name: "Sam") }
  let(:job) { create(:job, title: "Rails Engineer", company: invitation.company) }
  let(:engineer) { create(:user, :with_profile, name: "Ada Lovelace") }

  before { engineer.profile.update!(headline: "Rails engineer since 2010") }

  it "goes from an invitation to a candidate" do
    visit "/join/#{invitation.code}"
    fill_in "Your work address", with: "sam@#{invitation.company.domains.first.domain}"
    perform_enqueued_jobs do
      click_on "Send me the link"

      expect(page).to have_text("We sent a link to sam@")
    end

    visit URI(ActionMailer::Base.deliveries.last.text_part.body.decoded[%r{https?://\S+registration/new\S+}]).request_uri
    click_on "Join"

    expect(page).to have_text("Nobody yet")

    sign_in_as(engineer)
    visit "/my/jobs/#{job.slug}/introductions/new"
    fill_in "Why this job, in your words", with: "I love payroll"
    click_on "Ask for the introduction"

    expect(page).to have_text("Sent! An organizer reads it next")

    engineer.introductions.sole.pass_on_to_cabinet

    sign_in_as(User.find_by(name: "Sam"))
    visit "/recruiting/candidates"
    click_on "Ada Lovelace"

    expect(page).to have_text("I love payroll")

    select "Interviewing", from: "Stage"
    click_on "Move"

    expect(page).to have_text("Saved")

    within("nav[aria-label='Recruiting']") { click_on "Candidates" }

    expect(page).to have_css("h2", text: "Interviewing")
  end
end
