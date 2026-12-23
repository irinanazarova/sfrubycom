class Recruiting::BaseController < ApplicationController
  include VisitCounted

  before_action :authenticate!, :require_recruiter

  private

  def current_recruiter = current_user.recruiter

  def require_recruiter
    raise ActionController::RoutingError, "Not Found" unless current_recruiter

    render "recruiting/closed", status: :forbidden unless current_recruiter.active?
  end
end
