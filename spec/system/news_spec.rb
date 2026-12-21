require "system_helper"

describe "News" do
  before do
    create(:news_item, headline: "Gusto raises a Series F", category: "funding", published_on: Date.new(2026, 11, 3))
    create(:news_item, :with_reaction, headline: "Rails 8.2 ships", category: "product", source: "Ruby on Rails", published_on: Date.new(2026, 11, 2))
    create(:news_item, headline: "Blue Ridge Ruby returns", category: "community", published_on: Date.new(2026, 11, 1))
  end

  it "filters the news by category and by a search" do
    sign_in_as(create(:user, :admin))
    visit "/news"

    expect(page).to have_css("article", count: 3)
    expect(page).to have_link("Ada Lovelace, “Why it matters”")

    click_on "Funding"
    expect(page).to have_css("article", count: 1)
    click_on "Product"
    expect(page).to have_css("article", count: 2)
    expect(page).to have_current_path("/news?category=funding%2Cproduct")

    fill_in "q", with: "rails"
    expect(page).to have_css("article", count: 1)
    expect(page).to have_text("Rails 8.2 ships")

    fill_in "q", with: "nothing like this"
    expect(page).to have_text("Try a different category or search term.")
  end
end
