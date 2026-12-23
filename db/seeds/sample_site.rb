conference_2025, conference_2026, conference_2027 = [2025, 2026, 2027].map { Conference.find_by!(year: it) }

company = ->(name, **attributes) { Company.create!(name:, slug: name.parameterize, url: "https://#{name.parameterize}.example.com", **attributes) }

evil_martians = Company.create!(name: "Evil Martians", slug: "evil-martians", url: "https://evilmartians.com")
harborline = company.call("Harborline", ruby_product: true, founded_year: 2019, funding_stage: "series_b", funding: "$40M Series B",
  growth_stage: "growth", industry: "Logistics", description: "Plans the routes of delivery fleets.")
tidepool = company.call("Tidepool Clinic", ruby_product: true, founded_year: 2022, funding_stage: "seed", funding: "$4.4M seed",
  growth_stage: "seed", industry: "Healthcare", description: "Books and bills visits for small clinics.")
gearbox = company.call("Gearbox Labs", ruby_product: true, founded_year: 2015, funding_stage: "series_c_plus", valuation_usd: 1_200_000_000,
  growth_stage: "large", industry: "Developer Tools", description: "Runs the test suites of large teams in parallel.")
lanternworks = company.call("Lanternworks", founded_year: 2012, growth_stage: "growth", industry: "Energy")

{harborline => "px-island.png", tidepool => "px-heart.png", gearbox => "px-briefcase.png", lanternworks => "px-coin.png"}.each do |owner, icon|
  owner.logo.attach(io: Rails.public_path.join(icon).open, filename: icon)
end

harborline.create_host_profile!(summary: "Route planning for delivery fleets, on Rails since the first commit.",
  ruby_connection: "The planner and the driver API are one Rails app.", tag: "Built with Rails", founders: "Marta Quill and Jon Abara")
harborline.open_source_projects.create!(name: "route_parcel", url: "https://github.com/example/route_parcel", description: "Splits a route into shifts")
gearbox.create_host_profile!(summary: "A test runner that splits a suite across machines.", tag: "Ruby tooling")

venue_time = ->(date, hour, minute = 0) { ActiveSupport::TimeZone["America/Los_Angeles"].local(date.year, date.month, date.day, hour, minute) }

meetup = lambda do |host, date, **attributes|
  luma_id = "evt-sample-#{date.iso8601}"
  Event.create!(luma_id:, luma_url: "https://luma.com/#{luma_id}", name: "SF Ruby Meetup @ #{host.name}", kind: "meetup", host_company: host,
    starts_at: venue_time.call(date, 18), ends_at: venue_time.call(date, 21), time_zone: "America/Los_Angeles",
    venue: host.name, address: "San Francisco, CA", **attributes)
end

today = conference_2027.local_today
meetup.call(gearbox, today + 2.weeks, registration_open: true, spots_remaining: 12)
last_meetup = meetup.call(harborline, today - 2.weeks)
earlier_meetup = meetup.call(gearbox, today - 6.weeks)

talk = lambda do |title, speaker_name, employer, role: "Staff Engineer", **attributes|
  person = Person.find_or_create_by!(slug: speaker_name.parameterize) { it.name = speaker_name }
  Talk.create!(title:, slug: title.parameterize, kind: "talk", description: "#{speaker_name} shows how #{employer.name} did it.", **attributes).tap do |record|
    record.speakers.create!(person:, company: employer, role:, bio: "#{speaker_name} works on Rails at #{employer.name}.")
  end
end

sample_youtube_ids = (1..).lazy.map { format("sample-%04d", it) }.each_entry

meetup_talks = {
  last_meetup => [talk.call("Moving a planner to Solid Queue", "Marta Quill", harborline, event: last_meetup),
    talk.call("Tidepool Clinic in five minutes", "Noor Halvorsen", tidepool, role: "Founder", kind: "demo", company: tidepool, event: last_meetup)],
  earlier_meetup => [talk.call("Two thousand specs in a minute", "Ines Okafor", gearbox, event: earlier_meetup)]
}
meetup_talks.each do |event, talks|
  video = Video.create!(youtube_id: sample_youtube_ids.next, title: "#{event.name}, #{event.local_date.to_fs(:long)}", recorded_on: event.local_date, event:)
  talks.each_with_index { |record, position| video.chapters.create!(talk: record, position:, start_second: position * 25.minutes.to_i) }
end

Video.create!(youtube_id: sample_youtube_ids.next, title: "Noor Halvorsen (Tidepool Clinic) - Startups on Rails", recorded_on: today - 3.months,
  series: "Startups on Rails", presenter_name: "Noor Halvorsen", presenter_role: "Founder", presenter_company: tidepool, interviewer_name: "Irina Nazarova")

programs = {
  conference_2025 => {
    talk.call("Rails at the harbor", "Jon Abara", harborline, role: "CTO", kind: "keynote", conference: conference_2025) => 0,
    talk.call("A calm deploy", "Ines Okafor", gearbox, conference: conference_2025) => 0,
    talk.call("Billing without tears", "Noor Halvorsen", tidepool, role: "Founder", conference: conference_2025) => 1
  },
  conference_2026 => {
    talk.call("Ruby for the next ten years", "Ines Okafor", gearbox, role: "CTO", kind: "keynote", conference: conference_2026) => 0,
    talk.call("Agents that open pull requests", "Marta Quill", harborline, conference: conference_2026) => 0,
    talk.call("Gearbox Labs on stage", "Teo Lindqvist", gearbox, kind: "demo", company: gearbox, conference: conference_2026) => 1
  }
}
programs.each do |conference, day_offsets_by_talk|
  day_offsets_by_talk.group_by(&:last).each do |day_offset, talks|
    date = conference.starts_on + day_offset
    conference.days.create!(date:, theme: "Day #{day_offset + 1}", tagline: "Sample talks for development.")
    conference.schedule_blocks.create!(kind: "doors", title: "Doors open", starts_at: venue_time.call(date, 9), ends_at: venue_time.call(date, 10))

    talks.each_with_index do |(record, _), position|
      starts_at = venue_time.call(date, 10 + position)
      block = conference.schedule_blocks.create!(kind: record.keynote? ? "keynote" : "talks", starts_at:, ends_at: starts_at + 40.minutes)
      block.slots.create!(talk: record, starts_at:)
      video = Video.create!(youtube_id: sample_youtube_ids.next, title: record.title, recorded_on: date, conference:, position:, duration_seconds: 30.minutes.to_i)
      video.chapters.create!(talk: record, start_second: 0)
    end
  end
end

conference_2026.crew_members.create!(person: Person.create!(name: "Robin Castellanos", slug: "robin-castellanos"), role: "volunteer")
{gearbox => 7, harborline => 4, tidepool => 2}.each do |attending_company, attendees_count|
  team = conference_2026.teams.create!(company: attending_company, attendees_count:)
  team.cloud_cards.create!(person_name: "#{attending_company.name} teammate", url: "https://clouds.sfruby.com/e/sample/#{attending_company.slug}")
end

[conference_2025, conference_2026].each do |conference|
  {
    {name: "Organizers", organizers: true, logo_size: "lg", heading_tone: "muted"} => [evil_martians],
    {name: "Ruby Sponsors", logo_size: "lg", job_board: conference != conference_2025} => [gearbox, harborline],
    {name: "Emerald Sponsors", logo_size: "md", heading_tone: "emerald", job_board: conference != conference_2025} => [lanternworks]
  }.each_with_index do |(tier_attributes, sponsors), tier_position|
    tier = conference.sponsor_tiers.create!(position: tier_position, **tier_attributes)
    sponsors.each_with_index { |sponsor, position| tier.sponsorships.create!(company: sponsor, position:) }
  end
end

[conference_2025, conference_2026, conference_2027].each do |conference|
  [
    {name: "Pickaxe", price_usd: 20_000, featured: true, badge: "Year-round hiring", summary: "Bring a larger team and hire through the year.",
     benefits: ["Premium exhibition space", "Up to 10 conference tickets"], payment_url: "https://buy.stripe.com/sample-pickaxe"},
    {name: "Ruby", price_usd: 10_000, summary: "A dedicated place to meet the community.",
     benefits: ["Dedicated exhibition space", "Up to 5 conference tickets"], payment_url: "https://buy.stripe.com/sample-ruby"},
    {name: "Emerald", price_usd: 4_000, summary: "Join the conversations with a small team.",
     benefits: ["Up to 2 conference tickets", "1 featured job on the SF Ruby job board"], payment_url: "https://buy.stripe.com/sample-emerald"},
    {name: "Host a community event", price_label: "With Ruby or Pickaxe", contact_label: "Ask about hosting", summary: "Make one of the community events yours.",
     benefits: ["At your office or a venue we choose together"]}
  ].each_with_index { |attributes, position| conference.sponsor_packages.create!(position:, slots: 5, slots_claimed: 1, **attributes) }
end

conference_2027.ticket_tiers.create!(name: "Early bird", price_usd: 250, ends_on: today + 2.months)
conference_2027.ticket_tiers.create!(name: "Regular", price_usd: 450, position: 1)

job = lambda do |title, employer, **attributes|
  slug = "#{title} #{employer.name}".parameterize
  Job.create!(slug:, title:, company: employer, location: "San Francisco (hybrid)", employment_type: "Full-time", url: "https://jobs.example.com/#{slug}",
    description: "Builds the Rails app of #{employer.name}.", chips: ["Backend"], posted_on: today, status: "live", **attributes)
end

job.call("Senior Rails Engineer", harborline, salary: "$180K - $230K", chips: ["Backend", "Hotwire", "PostgreSQL"])
job.call("Software Engineer, New Grad", tidepool, salary: "$120K - $140K", chips: ["Fullstack", "Mentorship"], posted_on: today - 3.days)
job.call("Staff Platform Engineer", gearbox, location: "Remote (US)", salary: "$220K - $280K", chips: ["Platform", "Sidekiq"], posted_on: today - 1.week)
job.call("Product Engineer", lanternworks, status: "pending_review")
job.call("Data Engineer", lanternworks, status: "held", hold_reason: "Waiting for the company to confirm the role")
job.call("Backend Engineer", tidepool, status: "archived", archived_at: today - 1.month, archive_reason: "The posting closed")

NewsItem.create!(slug: "harborline-series-b", published_on: today - 1.week, headline: "Harborline raises a Series B", category: "funding", company: harborline,
  summary: "Harborline raised $40M to plan more routes. The planner is a Rails app.", url: "https://news.example.com/harborline", source: "Sample News")

PhotoAlbum.create!(slug: "sample-2026", title: "SF Ruby Conference 2026", conference: conference_2026, featured: true,
  photo_urls: %w[/conf-2026-stage.webp /evilmartians.png].map { "https://sfruby.com#{it}" })
