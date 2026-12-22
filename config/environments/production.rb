require "active_support/core_ext/integer/time"

Rails.application.configure do
  config.enable_reloading = false

  config.eager_load = true

  config.consider_all_requests_local = false

  config.action_controller.perform_caching = true

  config.public_file_server.headers = {"cache-control" => "public, max-age=0, must-revalidate"}

  config.middleware.insert_before ActionDispatch::Static, Rack::Static,
    root: Rails.public_path.to_s, urls: %w[/assets /fonts], cascade: true,
    header_rules: [[:all, {"cache-control" => "public, max-age=#{1.year.to_i}, immutable"}]]

  config.active_storage.service = :local

  config.active_storage.resolve_model_to_route = :rails_storage_proxy

  config.assume_ssl = true

  config.force_ssl = true

  config.ssl_options = {redirect: {exclude: ->(request) { request.path == "/up" }}}

  config.log_tags = [:request_id]
  config.logger = ActiveSupport::TaggedLogging.logger($stdout)

  config.log_level = ENV.fetch("RAILS_LOG_LEVEL", "info")

  config.silence_healthcheck_path = "/up"

  config.active_support.report_deprecations = false

  config.cache_store = :memory_store

  config.active_job.queue_adapter = :solid_queue

  config.i18n.fallbacks = true

  config.active_record.dump_schema_after_migration = false

  config.active_record.attributes_for_inspect = [:id]
end
