require_relative "boot"

require "rails"
require "active_model/railtie"
require "active_job/railtie"
require "active_record/railtie"
require "active_storage/engine"
require "action_controller/railtie"
require "action_mailer/railtie"
require "action_view/railtie"
require "rails/test_unit/railtie"

Bundler.require(*Rails.groups)

require_relative "initializers/inflections"

module SFRuby
  class Application < Rails::Application
    config.anyway_config.autoload_static_config_path = "config/configs"

    config.load_defaults 8.2

    config.autoload_lib(ignore: %w[assets sfruby tasks])

    config.i18n.available_locales = %i[en]
    config.i18n.default_locale = :en

    config.generators do |g|
      g.helper = false
      g.system_tests = nil
      g.test_framework :rspec, view_specs: false, routing_specs: false
      g.fixture_replacement :factory_bot, dir: "spec/factories"
    end

    config.app = AppConfig
    config.action_dispatch.trusted_proxies = AppConfig.trusted_proxies
    config.time_zone = config.app.time_zone
    config.mailer = MailerConfig
    config.smtp = SMTPConfig

    if config.app.host
      config.action_controller.default_url_options = config.action_mailer.default_url_options = config.app.url_options

      config.action_controller.asset_host = config.app.asset_host
      config.action_mailer.asset_host = config.app.asset_host
    end

    config.action_view.escape_ignore_list = [Mime[:text].to_s, Mime[:md].to_s]

    config.action_dispatch.rescue_responses["ActionPolicy::Unauthorized"] = :forbidden

    config.exceptions_app = ->(env) do
      if env["PATH_INFO"] == "/#{Rack::Utils.status_code(:not_found)}"
        ErrorsController.action(:not_found).call(env)
      else
        ActionDispatch::PublicExceptions.new(Rails.public_path).call(env)
      end
    end

    config.action_mailer.default_options = config.mailer.to_default_options
    if config.smtp.configured?
      config.action_mailer.delivery_method = :smtp
      config.action_mailer.smtp_settings = config.smtp.to_settings
    end

    config.solid_queue.connects_to = {database: {writing: :queue}}
    config.solid_queue.silence_polling = true
    config.mission_control.jobs.base_controller_class = "AdminController"
    config.mission_control.jobs.http_basic_auth_enabled = false

    config.lookbook_enabled = Rails.env.local? || ENV["LOOKBOOK_ENABLED"] == "true"
    if config.lookbook_enabled
      require "lookbook"

      config.autoload_paths << Rails.root.join("lookbook/previews")
      config.autoload_paths << Rails.root.join("lookbook/lib")
      config.paths["app/views"] << Rails.root.join("lookbook/app/views")
      config.paths["app/controllers"] << Rails.root.join("lookbook/app/controllers")
      config.view_component.previews.paths << Rails.root.join("lookbook/previews")
      config.lookbook.preview_controller = "LookbookController"
      config.lookbook.preview_display_options = {theme: %w[light dark], viewport: %w[desktop mobile]}
    end
  end
end
