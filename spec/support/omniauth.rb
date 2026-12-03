OmniAuth.config.test_mode = true

RSpec.configure do |config|
  config.after { OmniAuth.config.mock_auth.slice!(:default) }
end
