require "system_helper"

describe "Invitations" do
  specify "join via an invitation and sign in again by email" do
    Avo::Resources::User::InviteAction.new.handle(query: [], fields: {email: "invited@example.com"})

    perform_enqueued_jobs

    open_email("invited@example.com")
    current_email.click_link "Accept the invitation"

    expect(page).to have_text "You are invited as invited@example.com"

    fill_in "Name", with: "Invited Organizer"
    click_on "Join"

    expect(page).to have_current_path(root_path)
    expect(page).to have_text "Welcome!"
    expect(User.find_by!(email: "invited@example.com").name).to eq("Invited Organizer")
  end

  specify "open an invitation for an existing account" do
    Avo::Resources::User::InviteAction.new.handle(query: [], fields: {email: "invited@example.com"})

    perform_enqueued_jobs

    create(:user, email: "invited@example.com")

    open_email("invited@example.com")
    current_email.click_link "Accept the invitation"

    expect(page).to have_current_path(auth_sign_in_path)
    expect(page).to have_text "An account with this email exists"
  end
end
