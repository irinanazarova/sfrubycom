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

  context "with the GitHub app" do
    around { |ex| GithubConfig.with(stars_client_id: "id", stars_client_secret: "hidden", &ex) }

    before do
      blog_post.update!(body: "We love [Spinel](https://github.com/matz/spinel).\n\nhttps://github.com/matz/spinel\n\nhttps://github.com/marcoroth/herb")
      allow(SecureRandom).to receive(:urlsafe_base64).and_return("known-state")
      allow(Github::Authorization).to receive(:new).and_return(instance_double(Github::Authorization, url: "/stars/callback?code=abc&state=known-state", token_for: "reader-token"))
      allow(Github::Client).to receive(:new).and_return(instance_double(Github::Client, star: true))
    end

    it "stars a repository, then the next one with no reload" do
      visit "/blog/#{blog_post.slug}"
      find("[data-star-slot='matz/spinel'][data-compact='true'] button").click

      expect(page).to have_css("[data-star-slot='matz/spinel'] [data-starred]", count: 2)

      page.execute_script("window.stillTheSamePage = true")
      find("[data-star-slot='marcoroth/herb'] button").click

      expect(page).to have_css("[data-star-slot='marcoroth/herb'] [data-starred]")
      expect(page.evaluate_script("window.stillTheSamePage")).to be(true)
    end
  end
end
