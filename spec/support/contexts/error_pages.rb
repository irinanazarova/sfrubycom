RSpec.shared_context "shared:error_pages" do
  around do |example|
    env_config = Rails.application.env_config
    show_detailed_exceptions = env_config["action_dispatch.show_detailed_exceptions"]
    env_config["action_dispatch.show_detailed_exceptions"] = false
    example.run
  ensure
    env_config["action_dispatch.show_detailed_exceptions"] = show_detailed_exceptions
  end
end

RSpec.configure do |config|
  config.include_context "shared:error_pages", :error_pages
end
