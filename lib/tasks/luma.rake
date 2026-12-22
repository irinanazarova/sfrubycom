namespace :luma do
  desc "Sync the events of the SF Ruby calendar from Luma (needs LUMA_API_KEY and LUMA_CALENDAR_ID)"
  task sync: :environment do
    abort "Set LUMA_API_KEY and LUMA_CALENDAR_ID" unless LumaConfig.configured?

    events = Event::LumaSync.new.call
    $stdout.puts "### Synced #{events.size} events"
  end
end
