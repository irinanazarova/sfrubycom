require "system_helper"

describe "Feedback" do
  let(:user) { create(:user, name: "Ada Lovelace") }
  let(:organizer) { create(:user, :admin) }

  it "goes from a page of the person to the product review" do
    sign_in_as(user)
    visit "/jobs"
    click_on "Give feedback"
    choose "An idea"
    fill_in "Your message", with: "Show the team size"
    click_on "Send"

    expect(page).to have_text("Thank you! We read every message")

    sign_in_as(organizer)
    visit "/admin/product"

    expect(page).to have_text("Show the team size")
    expect(page).to have_text("Ada Lovelace · idea · /jobs")

    within("table", match: :first) { expect(page).to have_css("tr", text: /Gave feedback\s1/) }
  end
end
