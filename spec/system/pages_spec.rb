require "system_helper"

describe "Host" do
  it "opens the email sheet to apply to host" do
    visit "/host"

    click_on "Apply to host", match: :first

    within("dialog[open]") do
      expect(page).to have_text(CommunityConfig.contact_email)
      expect(page).to have_link("Open in email app", href: "mailto:#{CommunityConfig.contact_email}?subject=Hosting%20an%20SF%20Ruby%20Meetup")
    end
  end
end

describe "Scholarship" do
  it "counts the days to the deadline, then says that applications are closed" do
    travel_to Time.find_zone(AppConfig.time_zone).local(2026, 10, 1, 12)
    visit "/scholarship"
    expect(page).to have_text("Apply by October 30, 11:59 pm Pacific (29 days left)")
    expect(page).to have_link(href: CommunityConfig.scholarship_application_url)

    travel_to Time.find_zone(AppConfig.time_zone).local(2026, 10, 30, 12)
    visit "/scholarship"
    expect(page).to have_text("(closing today)")

    travel_to Time.find_zone(AppConfig.time_zone).local(2026, 10, 31, 0, 1)
    visit "/scholarship"
    expect(page).to have_text("Applications closed on October 30, 11:59 pm Pacific.")
    expect(page).to have_no_link(href: CommunityConfig.scholarship_application_url)
    expect(page).to have_link("See the 2027 conference", href: "/#conference")
  end
end

describe "Ruby vs Python" do
  it "charts the benchmarks and the frameworks, and gives a short answer with a button to copy it" do
    visit "/ruby-vs-python"

    report = BenchmarkReport.ruby_vs_python
    expect(page).to have_css("h1", text: "Ruby with ZJIT is 4x faster than CPython")
    expect(page).to have_css("#small-programs svg[aria-label*='Mandelbrot']")
    expect(page).to have_css("#frameworks svg[aria-label*='FastAPI 909/s']")
    within("#answer") do
      expect(page).to have_text(report.ruby_short)
      expect(page).to have_button("Copy with the link")
    end
  end
end

describe "Why Ruby" do
  it "makes the case with the measured numbers and links the full comparison" do
    visit "/why-ruby"

    expect(page).to have_css("svg[aria-label*='Mandelbrot']")
    expect(page).to have_link("See the full comparison", href: "/ruby-vs-python")
    expect(page).to have_link("small programs", href: RubyTools.url("Are We Fast Yet"))
  end
end
