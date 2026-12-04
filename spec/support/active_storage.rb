RSpec.configure do |config|
  config.after(:suite) { FileUtils.rm_rf(ActiveStorage::Blob.services.fetch(:test).root) }
end
