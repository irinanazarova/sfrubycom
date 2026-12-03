require "rails_helper"

require "capybara/cuprite"
require "capybara/thruster"
require "capybara/email/rspec"

Capybara.default_max_wait_time = 2
Capybara.server_port = 3002
Capybara.server = :thruster, {
  debug: ENV["DEBUG"] == "1",
  puma_options: {Silent: true, Threads: "5:5"}
}

Rails.application.default_url_options[:host] = ActionMailer::Base.default_url_options[:host] = Capybara.server_host
Rails.application.default_url_options[:port] = ActionMailer::Base.default_url_options[:port] = Capybara.server_port
ActionController::Base.asset_host = ActionMailer::Base.asset_host = "http://#{Capybara.server_host}:#{Capybara.server_port}"

RSpec.configure do |config|
  config.include AuthTestHelper::System, type: :system
  config.include ActiveJob::TestHelper, type: :system

  config.prepend_before(:each, type: :system) do
    OmniAuth.config.test_mode = false

    driven_by :cuprite,
      screen_size: [1400, 1400],
      options: {
        headless: ENV["HEADY"].blank?,
        slowmo: ENV["SLOWMO"].presence&.to_f,
        browser_path: ENV["BROWSER_PATH"],
        browser_options: ENV["DOCKER"] ? {"no-sandbox" => nil} : {}
      }.compact
  end

  config.append_after(:each, type: :system) do
    OmniAuth.config.test_mode = true
  end

  config.after(:suite) do
    ActionDispatch::SystemTesting.rotate_screenshots
  end
end
