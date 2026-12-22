unless Rails.env.local? || ENV["DISABLE_DATABASE_ENVIRONMENT_CHECK"]
  warn "Seeds are for development, skip in #{Rails.env} (set DISABLE_DATABASE_ENVIRONMENT_CHECK=1 to load them)."
  return
end

User.find_or_create_by!(email: "admin@example.com") do |user|
  user.name = "SF Ruby Organizer"
  user.admin = true
end

Conference.find_or_create_by!(year: 2025) do |conference|
  conference.name = "San Francisco Ruby Conference 2025"
  conference.starts_on = Date.new(2025, 11, 19)
  conference.ends_on = Date.new(2025, 11, 21)
  conference.venue = "Fort Mason Center"
  conference.luma_url = "https://luma.com/sfrubyconf2025"
end

Conference.find_or_create_by!(year: 2026) do |conference|
  conference.name = "San Francisco Ruby Conference 2026"
  conference.starts_on = Date.new(2026, 11, 10)
  conference.ends_on = Date.new(2026, 11, 12)
  conference.venue = "SFJAZZ"
  conference.luma_url = "https://luma.com/sfrubyconf2026"
end

Conference.find_or_create_by!(year: 2027) do |conference|
  conference.name = "San Francisco Ruby Conference 2027"
  conference.starts_on = Date.new(2027, 9, 9)
  conference.ends_on = Date.new(2027, 9, 9)
  conference.venue = "SFJAZZ"
  conference.luma_url = "https://luma.com/sfrubyconf2027"
end

if AstroConfig.root_path.join("src/data").exist?
  Astro::StartupsImport.new.call
  Astro::HostsImport.new.call
  Event::LumaSync.new.call if LumaConfig.configured?
  Astro::TalksImport.new.call
  Astro::VideosImport.new.call
  Astro::ScheduleImport.new.call
  Astro::CrewImport.new.call
  Astro::SponsorsImport.new.call
  Astro::TeamsImport.new.call
  Astro::TicketTiersImport.new.call
  Astro::JobsImport.new.call
  Astro::NewsImport.new.call
end
