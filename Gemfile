source "https://rubygems.org"

plugin "bundler-hyperdrive"

override "prism", version: :ignore_upper

gem "rails", github: "rails/rails"
gem "propshaft"
gem "sqlite3", ">= 2.1"
gem "puma", ">= 5.0"

gem "importmap-rails"
gem "turbo-rails"
gem "reactionview", "~> 0.6.2"
gem "lightningcss"
gem "image_processing", "~> 2.0", ">= 2.0.3"
gem "ruby-vips", "~> 2.2"

gem "avo", "~> 4.5", ">= 4.5.11"
gem "avo-icons"
gem "marksmith", "~> 1.0"
gem "commonmarker", "~> 3.1"

gem "lookbook", ">= 2.2.0", require: false
gem "view_component-contrib"

gem "premailer-rails"

gem "omniauth"
gem "omniauth-github"
gem "omniauth-rails_csrf_protection"

gem "action_policy", "~> 0.7.9"

gem "anyway_config"

gem "ruby_llm", "~> 2.2"

gem "solid_queue"
gem "mission_control-jobs"

gem "litestream"
gem "aws-sdk-s3", require: false

gem "bootsnap", require: false

gem "kamal", require: false

gem "thruster", require: false

group :development, :test do
  gem "debug", require: "debug/prelude"

  gem "bundler-audit", require: false

  gem "brakeman", require: false

  gem "archspec", require: false

  gem "isolator"
  gem "benchmark", require: false
end

group :development do
  gem "this_is_ruby", require: false
  gem "bundlebun", "~> 0.5", require: false

  gem "letter_opener_web"

  gem "web-console"

  gem "lefthook", require: false

  gem "rails-hyperdrive"
  gem "layered-rails-skills", require: false

  gem "ruby-lsp-rails", require: false
  gem "ruby-lsp-rspec", require: false
end

group :test do
  gem "rspec-rails"
  gem "factory_bot_rails"
  gem "faker"
  gem "fuubar"
  gem "test-prof"
  gem "n_plus_one_control"
  gem "ruby_llm-test"
  gem "capybara-thruster"

  gem "capybara"
  gem "capybara-email"
  gem "cuprite"
end

group :development do
  eval_gemfile "gemfiles/rubocop.gemfile"
end
