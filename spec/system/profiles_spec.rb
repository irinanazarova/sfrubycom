require "system_helper"

describe "Profiles" do
  let(:person) { create(:person, name: "Ada Lovelace") }
  let(:invitation) { create(:invitation, name: "Ada", person:, github_login: "ada") }

  before do
    OmniAuth.config.test_mode = true
    create(:talk_speaker, person:, talk: create(:talk, title: "Fast Rails"))
    create(:check_in, gathering: create(:event, name: "SF Ruby Meetup @ Sentry"), email: "ada@example.com")
    OmniAuth.config.mock_auth[:developer] = OmniAuth::AuthHash.new(
      provider: "github", uid: "42", info: {email: "ada@example.com", name: "Ada Lovelace", nickname: "ada"}
    )
  end

  it "joins by an invitation, publishes the profile with the talks and the check-ins, then deletes the account" do
    visit "/join/#{invitation.code}"

    expect(page).to have_text("Ada, you are invited")

    click_on "Sign in with Developer Login"

    expect(page).to have_current_path("/my/profile")
    expect(page).to have_text("Fast Rails")
    expect(page).to have_text("Checked in at 1 SF Ruby event")

    fill_in "What you do", with: "Rails engineer"
    check "Make my profile public at sfruby.com/p/ada"
    check "Show the events where I checked in"
    click_on "Save"

    expect(page).to have_text("Your profile is public")

    sign_out
    visit "/p/ada"

    expect(page).to have_text("Rails engineer")
    expect(page).to have_text("SF Ruby Meetup @ Sentry")

    sign_in_as(User.find_by!(email: "ada@example.com"))
    visit "/my/account"
    check "I want to delete my account"
    click_on "Delete my account"

    expect(page).to have_text("Your account is deleted")
    expect(User.count).to eq(0)
  end
end
