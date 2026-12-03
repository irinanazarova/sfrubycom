require "rails_helper"

describe "/dev/lookbook/preview", :noauth, type: :request do
  before_all { Rails.application.load_seed }

  around do |ex|
    writes = []
    callback = ->(*, payload) do
      sql = payload[:sql]
      writes << sql if sql.match?(/\A\s*(INSERT|UPDATE|DELETE)\b/i) && !sql.include?("active_storage_")
    end

    ActiveSupport::Notifications.subscribed(callback, "sql.active_record") { ex.run }

    expect(writes).to be_empty, "previews must build records in memory, but wrote:\n#{writes.join("\n")}"
  end

  Lookbook.previews.each do |preview|
    preview.scenarios.each do |scenario|
      describe "GET /#{scenario.lookup_path}" do
        let(:request) { get "/dev/lookbook/preview/#{scenario.lookup_path}" }

        specify do
          is_expected.to have_http_status(:ok)
        end
      end
    end
  end
end
