require "system_helper"

describe "Impersonation" do
  let(:admin) { create(:user, :admin) }

  before do
    create(:user, :with_profile, name: "Ada Lovelace")
    sign_in_as(admin)
  end

  it "shows the site as another person until the admin stops" do
    visit "/admin/resources/users"
    click_on "See as this person"

    expect(page).to have_current_path("/my/profile")
    expect(page).to have_text("You see the site as Ada Lovelace")

    fill_in "What you do", with: "Changed by an organizer"
    click_on "Save"
    expect(page).to have_text("Nothing was changed")

    visit "/jobs"
    click_on "Stop"

    expect(page).to have_current_path("/admin/resources/users")
    visit "/jobs"
    expect(page).to have_no_text("You see the site as")
  end

  it "changes nothing from a page that is still open after the view ended" do
    visit "/admin/resources/users"
    click_on "See as this person"
    expect(page).to have_text("You see the site as Ada Lovelace")
    old_tab = current_window
    within_window(open_new_window) do
      visit "/jobs"
      click_on "Stop"
      expect(page).to have_current_path("/admin/resources/users")
    end
    switch_to_window(old_tab)

    fill_in "Name", with: "Somebody Else"
    click_on "Save"

    expect(page).to have_text("Nothing was changed")
    expect(User.pluck(:name)).not_to include("Somebody Else")
  end

  it "changes nothing from a page that was open before the view started" do
    visit "/my/profile"
    fill_in "Name", with: "Somebody Else"
    own_tab = current_window
    within_window(open_new_window) do
      visit "/admin/resources/users"
      click_on "See as this person"
      expect(page).to have_text("You see the site as Ada Lovelace")
    end
    switch_to_window(own_tab)
    click_on "Save"

    expect(page).to have_text("You see the site as Ada Lovelace, so nothing was changed")
    expect(User.pluck(:name)).not_to include("Somebody Else")
  end

  it "lets the admin sign out" do
    visit "/admin/resources/users"
    click_on "See as this person"
    expect(page).to have_text("You see the site as Ada Lovelace")

    visit "/my/account"
    click_on "Sign out"

    expect(page).to have_current_path("/auth/sign_in")
    expect(Impersonation.active).to be_empty
  end
end
