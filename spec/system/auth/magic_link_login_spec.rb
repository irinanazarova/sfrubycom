require "system_helper"

describe "Authentication via magic link" do
  let_it_be(:user) { create(:user, name: "Kraken", email: "kraken@example.com") }

  specify "request magic link and login via link in the email" do
    visit auth_sign_in_url

    expect(page).to have_button "Email me a link"

    fill_in "Email", with: user.email

    click_on "Email me a link"

    expect(page).to have_content "Check your inbox"

    perform_enqueued_jobs

    expect(all_emails).not_to be_empty

    open_email(user.email)

    current_email.click_link "Sign in"

    expect(page).to have_current_path(root_path)
    expect(page).to have_content "Signed in successfully"
  end
end
