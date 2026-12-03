begin
  require "rspec/core/rake_task"

  namespace :lookbook do
    desc "Run the Lookbook specs (lookbook/spec)"
    RSpec::Core::RakeTask.new(:spec) do |t|
      t.pattern = "lookbook/spec/**/*_spec.rb"
    end
  end
rescue LoadError
end
