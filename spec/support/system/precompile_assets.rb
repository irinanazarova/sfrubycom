# Precompile assets once before system specs, so that compiling them on the first request
# does not hit the Capybara timeouts. CI precompiles them in a separate step.
RSpec.configure do |config|
  config.before(:suite) do
    if ENV["CI"] == "true"
      $stdout.puts "\n⚙️  Assets precompilation skipped on CI.\n"
      next
    end

    if config.filter_run_excluding[:type] == :system
      $stdout.puts "\n🚀️  No system test selected. Skip assets compilation.\n"
      next
    end

    $stdout.puts "\n🐢  Precompiling assets.\n"
    original_stdout = $stdout.clone

    start = Time.current
    begin
      $stdout.reopen(File.new(File::NULL, "w"))

      require "rake"
      Rails.application.load_tasks
      Rake::Task["assets:precompile"].invoke
    ensure
      $stdout.reopen(original_stdout)
      $stdout.puts "Finished in #{(Time.current - start).round(2)} seconds"
    end
  end
end
