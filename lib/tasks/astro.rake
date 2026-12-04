namespace :astro do
  namespace :import do
    desc "Import the startups from the Astro site (src/data/startups.js and the demo videos of src/data/talks.js)"
    task startups: :environment do
      companies = Company::StartupsImport.new.call
      $stdout.puts "### Imported #{companies.size} startups"
    end
  end
end
