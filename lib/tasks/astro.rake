namespace :astro do
  desc "Import everything that still lives in the Astro site, in order: startups, hosts, the Luma events (when LUMA_API_KEY is set), talks, videos, the conference schedules, the crew, sponsors, the teams in the 2026 room, ticket tiers, jobs, the job board watchlist, news, photo albums"
  task import: %w[import:startups import:hosts] do
    Rake::Task["luma:sync"].invoke if LumaConfig.configured?
    Rake::Task["astro:import:talks"].invoke
    Rake::Task["astro:import:videos"].invoke
    Rake::Task["astro:import:schedule"].invoke
    Rake::Task["astro:import:crew"].invoke
    Rake::Task["astro:import:sponsors"].invoke
    Rake::Task["astro:import:teams"].invoke
    Rake::Task["astro:import:ticket_tiers"].invoke
    Rake::Task["astro:import:jobs"].invoke
    Rake::Task["astro:import:job_watchlist"].invoke
    Rake::Task["astro:import:news"].invoke
    Rake::Task["astro:import:photo_albums"].invoke
  end

  namespace :import do
    desc "Import the startups from the Astro site (src/data/startups.js)"
    task startups: :environment do
      companies = Astro::StartupsImport.new.call
      $stdout.puts "### Imported #{companies.size} startups"
    end

    desc "Import the meetup hosts and their profiles from the Astro site (src/data/hosts.js)"
    task hosts: :environment do
      companies = Astro::HostsImport.new.call
      $stdout.puts "### Imported #{companies.size} hosts"
    end

    desc "Import the talks and speakers: the 2025 program, the meetup recordings with their videos and the 2026 schedule with the titles, abstracts and bios of the CFP app (src/content/cfp-talks.json). Needs the events: run luma:sync first"
    task talks: :environment do
      result = Astro::TalksImport.new.call
      $stdout.puts "### Imported #{result.talks.size} talks"
      $stdout.puts "### No meetup event for the recordings #{result.unmatched_recordings.join(", ")}" if result.unmatched_recordings.any?
    end

    desc "Import the conference talk videos, the startup demos and the interviews from the Astro site (src/data/talks.js, src/data/videos-2026.js, src/data/em-videos.js, with the summaries of src/content/talk-summaries.json). Needs the talks: run astro:import:talks first"
    task videos: :environment do
      videos = Astro::VideosImport.new.call
      $stdout.puts "### Imported #{videos.size} videos"
    end

    desc "Import the conference schedules: the days, the blocks, the talk slots and the conversation groups of 2025 and 2026 (src/data/schedule.js, src/data/schedule-2026.js). Needs the talks: run astro:import:talks first"
    task schedule: :environment do
      blocks = Astro::ScheduleImport.new.call
      $stdout.puts "### Imported #{blocks.size} schedule blocks"
    end

    desc "Import the 2026 organizers and volunteers with their Cloud Card sprites (src/content/crew-2026.json)"
    task crew: :environment do
      members = Astro::CrewImport.new.call
      $stdout.puts "### Imported #{members.size} crew members"
    end

    desc "Import the sponsor tiers and sponsors of the 2025, 2026 and 2027 conferences, and the 2026 and 2027 sponsor packages, from the Astro site (src/data/sponsors.js, src/data/sponsor-tiers-2026.js, src/data/sponsor-tiers-2027.js)"
    task sponsors: :environment do
      result = Astro::SponsorsImport.new.call
      $stdout.puts "### Imported #{result.tiers.size} sponsor tiers and #{result.packages.size} sponsor packages"
    end

    desc "Import the companies that sent two or more people to the 2026 conference, with their Cloud Cards, from the Astro site (src/content/attending-companies.json, the sprites in public/attending)"
    task teams: :environment do
      teams = Astro::TeamsImport.new.call
      $stdout.puts "### Imported #{teams.size} teams in the 2026 room"
    end

    desc "Import the ticket tiers of the 2026 and 2027 conferences from the Astro site (src/data/conference-2026.js, src/data/conference-2027.js)"
    task ticket_tiers: :environment do
      tiers = Astro::TicketTiersImport.new.call
      $stdout.puts "### Imported #{tiers.size} ticket tiers"
    end

    desc "Import the job board from the Astro site (src/data/jobs.js, with the industry and stage of src/utils/jobFacets.js). Needs the sponsors: run astro:import:sponsors first"
    task jobs: :environment do
      jobs = Astro::JobsImport.new.call
      $stdout.puts "### Imported #{jobs.size} jobs"
    end

    desc "Import the job boards that the board scan watches for companies the job board never listed (src/data/job-watchlist.js)"
    task job_watchlist: :environment do
      boards = Astro::JobWatchlistImport.new.call
      $stdout.puts "### Imported #{boards.size} watched job boards"
    end

    desc "Import the news feed from the Astro site (src/content/news.json)"
    task news: :environment do
      items = Astro::NewsImport.new.call
      $stdout.puts "### Imported #{items.size} news items"
    end

    desc "Import the photo albums from the Astro site (src/data/events.js). Needs the conferences and the events"
    task photo_albums: :environment do
      albums = Astro::PhotoAlbumsImport.new.call
      $stdout.puts "### Imported #{albums.size} photo albums"
    end
  end
end

namespace :luma do
  desc "Sync the events of the SF Ruby calendar from Luma (needs LUMA_API_KEY and LUMA_CALENDAR_ID)"
  task sync: :environment do
    abort "Set LUMA_API_KEY and LUMA_CALENDAR_ID" unless LumaConfig.configured?

    events = Event::LumaSync.new.call
    $stdout.puts "### Synced #{events.size} events"
  end
end
