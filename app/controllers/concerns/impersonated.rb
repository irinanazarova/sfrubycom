module Impersonated
  extend ActiveSupport::Concern

  included do
    helper_method :impersonation
    before_action :refuse_change, if: :impersonation, unless: -> { request.get? || request.head? }
  end

  def current_user = impersonation&.user || super

  private

  def impersonation
    return @impersonation if instance_variable_defined?(:@impersonation)

    @impersonation = (find_impersonation if session[:impersonation_id] && signed_in_user)
  end

  def find_impersonation
    impersonation = Impersonation.active.find_by(id: session[:impersonation_id], organizer: signed_in_user)
    impersonation if impersonation && UserPolicy.new(impersonation.user, user: signed_in_user).apply(:impersonate?)
  end

  def refuse_change
    redirect_back_or_to root_path, allow_other_host: false, status: :see_other, alert: t("impersonations.view_only", name: impersonation.user.name)
  end
end
