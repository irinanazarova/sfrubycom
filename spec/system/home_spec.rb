require "system_helper"

describe "Home" do
  let_it_be(:conference) { create(:conference, year: 2027, starts_on: 1.year.from_now.to_date) }
  let_it_be(:early_bird) { create(:ticket_tier, conference:, name: "Early bird", price_usd: 199, ends_on: 1.month.from_now.to_date) }
  let_it_be(:recap) { create(:conference, year: 2026, starts_on: Date.new(2026, 11, 10), ends_on: Date.new(2026, 11, 12)) }
  let_it_be(:evil_martians) { create(:company, :with_logo, name: "Evil Martians", url: "https://evilmartians.com") }
  let_it_be(:buildkite) { create(:company, :with_logo, name: "Buildkite", url: "https://buildkite.com") }
  let_it_be(:keynote) do
    create(:talk, event: nil, conference: recap, kind: "keynote", title: "Solid Queue: two years on Rails").tap do |talk|
      create(:talk_speaker, talk:, person: create(:person, name: "Rosa Gutiérrez"), company: create(:company, name: "37signals"))
    end
  end
  let_it_be(:keynote_video) { create(:video, :conference_talk, conference: recap, recorded_on: Date.new(2026, 11, 11), duration_seconds: 1500) }
  let_it_be(:next_meetup) { create(:event, name: "SF Ruby Meetup, January @ Datadog", starts_at: 1.week.from_now, registration_open: true) }

  before_all do
    create(:sponsorship, sponsor_tier: create(:sponsor_tier, conference: recap, organizers: true, position: 0), company: evil_martians)
    create(:sponsorship, sponsor_tier: create(:sponsor_tier, conference: recap, position: 1), company: buildkite)
    create(:video_chapter, video: keynote_video, talk: keynote)
  end

  it "sells the upcoming conference with the tier on sale, thanks last year's sponsors and shows its talks" do
    visit "/"

    expect(page).to have_title("San Francisco Ruby Conference 2027 - SF Ruby")
    expect(page).to have_css("meta[name='description'][content*='Early bird tickets $199 until #{I18n.l(early_bird.ends_on, format: :month_day)}.']", visible: :all)
    expect(page).to have_css("h1", text: "San Francisco Ruby Conference 2027", visible: :all)
    expect(page).to have_text("YEAR THREE")
    expect(page).to have_link(href: conference.ticket_url("header"), class: "plausible-event-placement=header", text: "BUY TICKETS")

    hero_tickets = find_link(href: conference.ticket_url("hero"))
    expect(hero_tickets).to have_text("GET 2027 TICKETS")
    expect(hero_tickets).to have_text("$199 EARLY BIRD · UNTIL #{I18n.l(early_bird.ends_on, format: :month_day).upcase}")
    expect(hero_tickets[:class]).to include("plausible-event-placement=hero")
    expect(find_link(href: conference.ticket_url("hero-dragon"))[:class]).to include("plausible-event-placement=hero-dragon")

    within(".px-ticker") do
      expect(page).to have_text("ORGANIZED BY")
      expect(page).to have_text("2026 SPONSORS")
    end

    within("#recap") do
      expect(page).to have_css("h2", text: "THANK YOU, 2026")
      expect(page).to have_css("h3", text: "DAY 2 · AI-LIGHT")
      within(find_link(href: "/videos?v=#{keynote_video.youtube_id}")) do
        expect(page).to have_text("KEYNOTE")
        expect(page).to have_text("Solid Queue: two years on Rails")
        expect(page).to have_text("Rosa Gutiérrez, 37signals")
        expect(page).to have_text("25 MIN")
      end
    end
  end

  it "links each sponsor of the ticker only in its visible group, so the keyboard reaches a sponsor once per pass" do
    visit "/"

    expect(find(".px-ticker__group[aria-hidden='false']")).to have_link(href: "https://buildkite.com")
    expect(find(".px-ticker__group[aria-hidden='true']")).to have_no_link(href: "https://buildkite.com")
    expect(find(".px-ticker__group[aria-hidden='true']")).to have_css("img[alt='']")
  end

  it "draws the logo of the organizers larger than the logo of a sponsor" do
    visit "/"

    within(".px-ticker__group[aria-hidden='false']") do
      logo_height = ->(name) { first("img[alt='#{name}']").evaluate_script("this.getBoundingClientRect().height") }
      expect(logo_height.call("Evil Martians")).to be > logo_height.call("Buildkite")
    end
  end

  it "shows the next meetup and the community links, without the news" do
    visit "/"

    within("#meetup") do
      expect(page).to have_css("h2", text: "SF Ruby Meetup, January @ Datadog")
      expect(page).to have_link("RSVP on Luma", href: next_meetup.luma_url)
      expect(page).to have_link("Recordings and hosts", href: "/meetup")
    end

    within("#community") do
      expect(page).to have_link("Ruby jobs", href: "/jobs")
      expect(page).to have_link("Slack", href: CommunityConfig.slack_url)
      expect(page).to have_no_link("News")
    end
  end

  describe "the city" do
    let_it_be(:chime) { create(:company, name: "Chime", slug: "chime") }
    let_it_be(:attendee) { create(:cloud_card, :with_sprite, person_name: "Ada Lovelace", team: create(:conference_team, conference: recap, company: buildkite)) }

    before_all do
      create(:job, company: chime, title: "Senior Engineer")
      create(:job, company: chime, title: "New Grad Engineer")
      create(:job, title: "Rails Developer", description: "Payments, like Chime.")
    end

    it "counts the open roles, and names the person and the building under the pointer" do
      visit "/"

      within("#conf") do
        expect(page).to have_text("Every window is an open Ruby role: 3 at 2 companies")
        expect(page).to have_text(/\d+:\d\d [AP]M in San Francisco/)
        expect(page).to have_link("See all jobs", href: "/jobs")
        expect(page).to have_link("Sponsor 2027", href: "/sponsors")

        find("a[href='#{attendee.url}']").hover
        expect(page).to have_text("Ada Lovelace, Buildkite")
      end
    end

    it "opens the jobs of the building that a visitor clicks" do
      visit "/"
      expect(page).to have_css("canvas[width]")

      city = find("canvas").evaluate_script("this.getBoundingClientRect().toJSON()")
      towers_start, half_pyramid_px, pyramid_wall_above_bottom_px = 0.06, 40, 190
      pyramid = {x: city["left"] + (city["width"] * towers_start) + half_pyramid_px, y: city["bottom"] - pyramid_wall_above_bottom_px}
      mouse = page.driver.browser.mouse

      mouse.move(**pyramid)
      expect(page).to have_text("Chime: 2 open Ruby roles, 1 entry level")

      mouse.click(**pyramid)
      expect(page).to have_current_path("/jobs?company=chime")
      expect(page).to have_text("Showing 2 of 3 roles")

      click_on "Chime ×"
      expect(page).to have_text("Showing 3 of 3 roles")
      expect(page).to have_no_text("Only roles at")

      visit "/"
      expect(page).to have_text("Every window is an open Ruby role: 3 at 2 companies")
    end

    it "names a building at the first tap and opens its jobs at the second" do
      visit "/"
      expect(page).to have_css("canvas[width]")

      tap_pyramid = -> {
        find("canvas").execute_script(<<~JS)
          const { left, width, bottom } = this.getBoundingClientRect()
          const touch = { pointerType: "touch", bubbles: true, cancelable: true, clientX: left + width * 0.06 + 40, clientY: bottom - 190 }
          for (const type of ["pointerdown", "pointerup", "click"]) this.dispatchEvent(new PointerEvent(type, touch))
        JS
      }
      canvas_height = -> { find("canvas").evaluate_script("this.height") }

      tap_pyramid.call
      expect(page).to have_text("Chime: 2 open Ruby roles, 1 entry level")
      expect(page).to have_current_path("/")

      height_before = canvas_height.call
      find("[data-city-panorama]").execute_script("this.style.height = `${this.clientHeight + 60}px`")
      expect(page).to have_no_css("canvas[height='#{height_before}']")

      tap_pyramid.call
      expect(page).to have_current_path("/jobs?company=chime")
    end

    it "keeps still for visitors who prefer reduced motion" do
      visit "/"
      expect(page).to have_css("canvas[width]")
      page.execute_script("window.draws = 0; const draw = CanvasRenderingContext2D.prototype.putImageData; CanvasRenderingContext2D.prototype.putImageData = function (...args) { window.draws += 1; return draw.apply(this, args) }")
      draws_in_half_a_second = -> {
        page.execute_script("window.draws = 0")
        sleep 0.5
        page.evaluate_script("window.draws")
      }
      expect(draws_in_half_a_second.call).to be > 1

      page.driver.browser.page.command("Emulation.setEmulatedMedia", features: [{name: "prefers-reduced-motion", value: "reduce"}])

      draws_when_the_minute_changes = 1
      expect(draws_in_half_a_second.call).to be <= draws_when_the_minute_changes
    end

    it "puts the houses in a second row when one is too narrow for them" do
      visit "/"

      rows = page.evaluate_async_script(<<~JS)
        const done = arguments[0]
        import("city/skyline").then(({ layOutSkyline }) => {
          const houses = layOutSkyline(Array.from({ length: 50 }, () => ({ roles_count: 1 })), 360, { towerBase: 154, houseBase: 170 })
          const bases = [...new Set(houses.map(({ base }) => base))]
          done(bases.map((base) => houses.filter((house) => house.base === base).map(({ x, width }) => [x, x + width])))
        })
      JS

      expect(rows.map(&:size)).to eq([25, 25])
      expect(rows).to all(satisfy { |row| row.each_cons(2).all? { |(_, right), (left, _)| left > right } })
    end

    it "shows the city without roles" do
      Job.find_each(&:destroy!)

      visit "/"

      expect(page).to have_text("San Francisco, right now")
      expect(page).to have_no_button("Companies hiring")
    end

    it "lists the companies for visitors who do not use the picture" do
      visit "/"
      click_on "Companies hiring"

      within("dialog[open]") { click_on "Chime 2 roles, 1 entry level" }

      expect(page).to have_current_path("/jobs?company=chime")
    end
  end

  it "previews the sponsorship, the new jobs, the latest post and the latest recording above the recap" do
    create(:sponsor_package, conference:, price_usd: 4_000)
    create(:job, title: "Staff Engineer", slug: "staff-engineer")
    create(:job, title: "New Grad Engineer", slug: "new-grad-engineer")
    create(:post, title: "December at Sentry", slug: "december-at-sentry", published_at: 1.day.ago)
    chapter = create(:video_chapter, video: create(:video), start_second: 90, talk: create(:talk, title: "Autoloading in Rails"))

    visit "/"

    expect(page.all("section[id]").pluck(:id) & %w[sponsor newest-jobs latest-post latest-recording recap]).to eq(%w[sponsor newest-jobs latest-post latest-recording recap])
    within("#sponsor") { expect(page).to have_link("See packages from $4,000", href: "/sponsors") }
    within("#newest-jobs") do
      expect(page).to have_link("Staff Engineer", href: "/jobs#staff-engineer")
      expect(page).to have_link("New Grad Engineer", href: "/jobs#new-grad-engineer")
      expect(page).to have_link("All entry-level jobs", href: "/jobs?level=entry")
    end
    within("#latest-post") { expect(page).to have_link("December at Sentry", href: "/blog/december-at-sentry") }
    within("#latest-recording") { expect(page).to have_link("Autoloading in Rails", href: chapter.watch_url) }
  end

  it "leaves out the bands without records" do
    visit "/"

    expect(page).to have_css("#sponsor", text: /Become a sponsor/i)
    expect(page).to have_no_css("#newest-jobs, #latest-post, #latest-recording")
  end
end
