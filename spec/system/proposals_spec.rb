require "system_helper"

describe "Talk proposals" do
  let!(:member) { create(:user, name: "Ada Lovelace", email: "ada@example.com") }

  before { create(:event, starts_at: Time.zone.parse("2027-01-26 02:00 UTC"), host_company: create(:company, name: "Datadog")) }

  it "go from a guest's form through sign-in to the organizers, and can be edited and withdrawn" do
    travel_to Time.zone.local(2026, 12, 30, 20) do
      visit "/speak"
      fill_in "Title", with: "Three minutes of CI"

      within("figure") { expect(page).to have_text("Three minutes of CI") }

      fill_in "What will you show us?", with: "Now it takes 3."
      choose "20 minutes"
      check "Mon, Jan 25 at Datadog"
      fill_in "Your name", with: "Ada Lovelace"

      within("figure") { expect(page).to have_text("20 min") }

      click_on "Continue"

      expect(page).to have_text("Your talk is saved, but not sent yet")

      click_on "Continue with Developer Login"
      fill_in "Name", with: "Ada Lovelace"
      fill_in "Email", with: "ada@example.com"
      click_on "Sign In"

      expect(page).to have_text("Your talk is ready to send")
      expect(page).to have_field("Title", with: "Three minutes of CI")

      click_on "Send my talk"

      expect(page).to have_text("We have your talk")
      expect(page).to have_text("January 25")

      click_on "Edit"
      fill_in "Title", with: "Two minutes of CI"
      click_on "Save"

      expect(page).to have_text("Two minutes of CI")

      accept_confirm { click_on "Withdraw" }

      expect(page).to have_text("You withdrew this talk")
      expect(member.proposals.sole).to be_withdrawn
    end
  end
end
