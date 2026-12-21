require "system_helper"

describe "Page head" do
  it "names the page without its query as the canonical URL, and preloads no admin code" do
    visit "/jobs?level=entry&utm_source=slack"

    expect(page).to have_css("link[rel='canonical'][href='http://localhost:3000/jobs']", visible: :all)
    expect(page).to have_css("meta[property='og:url'][content='http://localhost:3000/jobs']", visible: :all)
    expect(page).to have_css("meta[name='twitter:image'][content='http://localhost:3000/og/jobs.png']", visible: :all)
    expect(page).to have_no_css("meta[name='robots']", visible: :all)
    expect(page).to have_no_css("link[rel='modulepreload'][href*='avo']", visible: :all)
  end

  it "keeps the sign-in page out of search indexes" do
    visit "/auth/sign_in"

    expect(page).to have_css("meta[name='robots'][content='noindex']", visible: :all)
    expect(page).to have_no_css("link[rel='canonical']", visible: :all)
  end

  context "on a page that does not exist", :error_pages do
    it "offers the ways out of the site's own not found page" do
      visit "/no-such-page"

      expect(page).to have_css("h1", text: /level not found/i)
      expect(page).to have_link("Jobs", href: "/jobs")
    end
  end
end
