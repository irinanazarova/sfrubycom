require "rails_helper"

describe "Home" do
  let_it_be(:conference) { create(:conference, year: 2027, starts_on: 1.year.from_now.to_date) }

  it "renders the page shell: the header over the sky, the tab bar and the footer" do
    get "/"

    expect(response).to have_http_status(:ok)
    page = Capybara.string(response.body)
    expect(page).to have_css("header[data-dark-hero='true'][data-solid='false']")
    expect(page).to have_css("nav#bottom-nav a[aria-current='page']", text: "Home")
    expect(page).to have_css("dialog#more-sheet a", text: "Startups")
    expect(page).to have_css("footer a", text: "Code of Conduct")
  end

  it "links Buy Tickets to the upcoming conference with the header placement" do
    get "/"

    link = Capybara.string(response.body).find("header a", text: "Buy Tickets")
    expect(link[:href]).to eq(conference.ticket_url("header"))
    expect(link[:class]).to include("plausible-event-placement=header")
  end

  it "names the conference in the hero, with a ticket button phones can reach" do
    get "/"

    page = Capybara.string(response.body)
    expect(page).to have_css("h1", text: conference.name)
    expect(page).to have_css("main", text: "Year 3")
    expect(page.find("main a", text: "Buy Tickets")[:href]).to eq(conference.ticket_url("hero"))
    expect(page).to have_css("a.skip-link[href='#main']")
    expect(page).to have_css("meta[property='og:image'][content$='/og/conference.png']", visible: :all)
  end
end
