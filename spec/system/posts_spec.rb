require "system_helper"

describe "Blog" do
  let_it_be(:blog_post) do
    create(:post, title: "December at Sentry", body: "[Jono's talk](https://youtu.be/8YZKBtf2a_w?t=3080)\n\nhttps://github.com/matz/spinel")
  end

  it "opens a post and plays a video in place" do
    visit "/blog"
    click_on "December at Sentry"

    expect(page).to have_css("h1", text: /December at Sentry/i)
    expect(page).to have_button("Star")

    click_on "Play: Jono’s talk"

    expect(page).to have_css("iframe[src*='8YZKBtf2a_w'][src*='start=3080']")
  end
end
