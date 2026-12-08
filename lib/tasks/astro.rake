namespace :astro do
  desc "Import everything that still lives in the Astro site, in order: startups, hosts, the Luma events (when LUMA_API_KEY is set), talks"
  task import: %w[import:startups import:hosts] do
    Rake::Task["luma:sync"].invoke if LumaConfig.configured?
    Rake::Task["astro:import:talks"].invoke
  end

  namespace :import do
    desc "Import the startups from the Astro site (src/data/startups.js and the demo videos of src/data/talks.js)"
    task startups: :environment do
      companies = Astro::StartupsImport.new.call
      $stdout.puts "### Imported #{companies.size} startups"
    end

    desc "Import the meetup hosts and their profiles from the Astro site (src/data/hosts.js)"
    task hosts: :environment do
      companies = Astro::HostsImport.new.call
      $stdout.puts "### Imported #{companies.size} hosts"
    end

    desc "Import the talks and speakers: the 2025 program, the meetup recordings with their videos and the 2026 schedule. Needs the events: run luma:sync first"
    task talks: :environment do
      result = Astro::TalksImport.new.call
      $stdout.puts "### Imported #{result.talks.size} talks"
      $stdout.puts "### No meetup event for the recordings #{result.unmatched_recordings.join(", ")}" if result.unmatched_recordings.any?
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
