require "system_helper"

describe "New posts by email" do
  it "goes from the form on a post to an email that ends with one click" do
    post = create(:post, title: "December notes")

    visit "/blog/#{post.slug}"
    fill_in "Email", with: "ada@example.com"
    click_on "Subscribe"
    expect(page).to have_text "Check your inbox"

    perform_enqueued_jobs
    open_email("ada@example.com")
    current_email.click_link "Confirm"
    click_on "Yes, send me new posts"
    expect(page).to have_text "New posts will come to ada@example.com"

    clear_emails
    Avo::Resources::Post::EmailSubscribersAction.new.handle(query: [post])
    3.times { perform_enqueued_jobs }
    open_email("ada@example.com")
    expect(current_email.subject).to eq("December notes")

    current_email.click_link "Unsubscribe"
    click_on "Unsubscribe"
    expect(page).to have_text "You are unsubscribed"
    expect(BlogSubscription.count).to eq(0)
  end
end
