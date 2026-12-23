module Impersonated
  extend ActiveSupport::Concern

  included do
    helper_method :impersonation
    before_action :refuse_change, if: -> { session.key?(:impersonation_id) }, unless: -> { request.get? || request.head? }
  end

  def current_user = impersonation&.user || super

  private

  def impersonation
    return @impersonation if instance_variable_defined?(:@impersonation)

    @impersonation = (find_impersonation if session.key?(:impersonation_id) && signed_in_user)
  end

  def find_impersonation
    Impersonation.active.find_by(id: session[:impersonation_id], organizer: signed_in_user)&.then { it if may_impersonate?(it.user) }
  end

  def may_impersonate?(person) = UserPolicy.new(person, user: signed_in_user).apply(:impersonate?)

  def login_user!(user)
    stop_impersonation
    super
  end

  def logout_user!
    stop_impersonation
    super
  end

  def stop_impersonation
    impersonation&.stop
    @impersonation = nil
  end

  def refuse_change
    flash[:alert] = impersonation ? t("impersonations.view_only", name: impersonation.user.name) : t("impersonations.ended")
    session.delete(:impersonation_id) unless impersonation

    if turbo_frame_request?
      render turbo_stream: turbo_stream.refresh(request_id: nil)
    else
      redirect_back_or_to root_path, allow_other_host: false, status: :see_other
    end
  end
end
