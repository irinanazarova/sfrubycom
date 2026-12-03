source "https://rubygems.org"

plugin "bundler-hyperdrive"

# Herb (ReActionView state) needs Prism 2; ruby-lsp still declares prism < 2.0
override "prism", version: :ignore_upper

# Use Rails 8.2 (Herb, Action Text w/ Lexxy, Action Cable next)
gem "rails", github: "rails/rails"
# The modern asset pipeline for Rails [https://github.com/rails/propshaft]
gem "propshaft"
# Use sqlite3 as the database for Active Record
gem "sqlite3", ">= 2.1"
# Use the Puma web server [https://github.com/puma/puma]
gem "puma", ">= 5.0"

# Use JavaScript with ESM import maps [https://github.com/rails/importmap-rails]
gem "importmap-rails"
# Hotwire's SPA-like page accelerator [https://turbo.hotwired.dev]
gem "turbo-rails"
# Hotwire's modest JavaScript framework [https://stimulus.hotwired.dev]
gem "stimulus-rails"
# Reactive HTML+ERB templates on top of Herb [https://reactionview.dev]
gem "reactionview", "~> 0.6.1"
# Required by Herb scoped styles (<style scoped>)
gem "lightningcss"

# Use Active Model has_secure_password [https://guides.rubyonrails.org/active_model_basics.html#securepassword]
# gem "bcrypt", "~> 3.1.7"

# Admin panel [https://docs.avohq.io/]
gem "avo", "~> 4.4"
# Icons (Tabler, Heroicons) with the `svg` helper; Avo uses it too [https://github.com/avo-hq/avo-icons]
gem "avo-icons"

# UI previews at /dev/lookbook [https://lookbook.build]
gem "lookbook", ">= 2.2.0", require: false
# Preview helpers for Lookbook (render partials with templates) [https://github.com/palkan/view_component-contrib]
gem "view_component-contrib"

# Inline email styles (app/views/mailers/email.css) at delivery [https://github.com/fphilipe/premailer-rails]
gem "premailer-rails"

# Authentication via OAuth providers [https://github.com/omniauth/omniauth]
gem "omniauth"
gem "omniauth-github"
# Provides a mitigation against CVE-2015-9284 [https://github.com/cookpad/omniauth-rails_csrf_protection]
gem "omniauth-rails_csrf_protection"

# Configuration [https://github.com/palkan/anyway_config]
gem "anyway_config"

# Use the database-backed adapters for Rails.cache, Active Job, and Action Cable
gem "solid_queue"
# Jobs dashboard at /dev/jobs (admins only) [https://github.com/rails/mission_control-jobs]
gem "mission_control-jobs"

# Reduces boot times through caching; required in config/boot.rb
gem "bootsnap", require: false

# Deploy this application anywhere as a Docker container [https://kamal-deploy.org]
gem "kamal", require: false

# Add HTTP asset caching/compression and X-Sendfile acceleration to Puma [https://github.com/basecamp/thruster/]
gem "thruster", require: false

group :development, :test do
  # See https://guides.rubyonrails.org/debugging_rails_applications.html#debugging-with-the-debug-gem
  gem "debug", require: "debug/prelude"

  # Audits gems for known security defects (use config/bundler-audit.yml to ignore issues)
  gem "bundler-audit", require: false

  # Static analysis for security vulnerabilities [https://brakemanscanner.org/]
  gem "brakeman", require: false

  # Static architecture linter [https://archspecrb.dev]
  gem "archspec", require: false

  # Transactional integrity [https://github.com/palkan/isolator]
  gem "isolator"
  gem "benchmark", require: false
end

group :development do
  # Bun for dev tools only (herb-lint) [https://github.com/yaroslav/bundlebun]
  gem "bundlebun", "~> 0.5", require: false

  # Preview emails in the browser at /dev/letters [https://github.com/fgrehm/letter_opener_web]
  gem "letter_opener_web"

  # Use console on exceptions pages [https://github.com/rails/web-console]
  gem "web-console"

  # Git hooks manager [https://github.com/evilmartians/lefthook]
  gem "lefthook", require: false

  # Stack-matched skills for AI coding agents [https://github.com/rails-hyperdrive/rails-hyperdrive]
  gem "rails-hyperdrive"
  gem "layered-rails-skills", require: false

  # Ruby LSP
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
  gem "capybara-thruster"

  # System tests
  gem "capybara"
  gem "capybara-email"
  gem "cuprite"
end

group :development do
  eval_gemfile "gemfiles/rubocop.gemfile"
end
