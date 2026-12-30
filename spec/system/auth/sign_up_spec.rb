require "system_helper"

describe "Free sign-up" do
  around { |ex| AppConfig.with(registration: "open", &ex) }

  it "takes a guest of the job board through the email and back to the board" do
    visit "/jobs?level=entry"
    click_on "Join free"
    fill_in "Email", with: "ada@example.com"
    click_on "Email me a link"
    expect(page).to have_text "Check your inbox"

    perform_enqueued_jobs
    open_email("ada@example.com")
    current_email.click_link "Create my account"

    fill_in "Name", with: "Ada"
    click_on "Join"

    expect(page).to have_text "Welcome!"
    expect(page).to have_current_path("/jobs?level=entry")
    expect(page).to have_button "Email me new jobs like these"
    expect(User.find_by!(email: "ada@example.com")).to be_engineer
  end
end
