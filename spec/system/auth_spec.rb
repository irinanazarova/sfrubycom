require "system_helper"

describe "Authentication" do
  let_it_be(:user) { create(:user, :admin, name: "Vova", email: "admin@evilmartians.com") }

  it "signs an organizer in via OAuth (developer) and returns to the admin panel" do
    visit "/admin"

    expect(page).to have_current_path "/auth/sign_in"

    click_on "Continue with Developer Login"

    expect(page).to have_text "User Info"

    fill_in "Name", with: "Vova"
    fill_in "Email", with: "admin@evilmartians.com"

    click_on "Sign In"

    expect(page).to have_current_path(%r{\A/admin})
  end
end
