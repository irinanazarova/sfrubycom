Avo.configure do |config|
  config.root_path = "/admin"
  config.home_path = -> do
    waiting = Job.pending_review.any? ? Avo::Resources::Job::StatusFilter.link_params("pending_review") : {}
    avo.resources_jobs_path(**waiting)
  end

  config.current_user_method = :current_user
  config.sign_out_path_name = :auth_sign_out_path

  config.authenticate_with do
    authenticate!
    raise ActionController::RoutingError.new("Not Found") if current_user && !current_user.admin?
  end

  config.authorization_client = nil
  config.explicit_authorization = true

  config.click_row_to_view_record = true
  config.app_name = -> { AppConfig.app_name }

  config.appearance = {
    accent: :brand,
    accent_colors: {
      color: "oklch(42% 0.08 195)",
      content: "oklch(50% 0.08 195)",
      foreground: "oklch(99% 0 0)"
    },
    chart_colors: ["#0B8AE2", "#34C683", "#2AB1EE", "#34C6A8"],
    logo: "/icon.png",
    logomark: "/icon.png",
    favicon: "/icon.png"
  }
end

Rails.configuration.to_prepare do
  Avo::ApplicationController.include Authenticated
end
