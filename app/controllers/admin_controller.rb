class AdminController < ApplicationController
  skip_before_action :refuse_change
  before_action :authenticate!, :require_admin

  def current_user = signed_in_user

  private

  def require_admin
    raise ActionController::RoutingError, "Not Found" unless current_user.admin?
  end
end
