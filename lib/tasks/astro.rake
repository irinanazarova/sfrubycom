namespace :astro do
  desc "Import everything that still lives in the Astro site"
  task import: %w[import:startups import:hosts]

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
  end
end
