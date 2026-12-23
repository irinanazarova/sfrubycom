class Recruiting::BaseController < ApplicationController
  include VisitCounted

  before_action :authenticate!, :require_recruiter
  verify_authorized

  private

  def current_recruiter = current_user.recruiter

  def require_recruiter
    raise ActionController::RoutingError, "Not Found" unless current_recruiter

    render "recruiting/closed", status: :forbidden unless allowed_to?(:manage?, current_recruiter)
  end

  def verify_authorized = scoped_count.zero? && super
end
