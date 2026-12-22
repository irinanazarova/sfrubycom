class UnsubscriptionsController < ApplicationController
  skip_forgery_protection only: :create

  before_action :set_alert

  def show
  end

  def create
    @alert&.destroy!
    @alert = nil
    render :show
  end

  private

  def allow_browser(**) = nil

  def set_alert
    @alert = JobAlert.find_by_token_for!(:unsubscribe, params[:job_alert_token])
  rescue ActiveRecord::RecordNotFound
    @alert = nil
  rescue ActiveSupport::MessageVerifier::InvalidSignature
    render :invalid_link, status: :not_found
  end
end
