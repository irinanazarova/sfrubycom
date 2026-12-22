Marksmith.configure do |config|
  config.automatically_mount_engine = false
  config.mount_path = "/admin/markdown"
end

Rails.configuration.to_prepare do
  Marksmith::ApplicationController.class_eval do
    include Authenticated

    before_action :authenticate!
    before_action :require_organizer

    private

    def require_organizer
      raise ActionController::RoutingError, "Not Found" unless current_user.admin?
    end
  end
end
