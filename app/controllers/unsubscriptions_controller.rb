class UnsubscriptionsController < ApplicationController
  include UnsubscribedByLink

  before_action :set_alert

  def show
  end

  def create
    @alert&.destroy!
    @alert = nil
    render :show
  end

  private

  def set_alert
    @alert = JobAlert.find_by_token_for!(:unsubscribe, params[:job_alert_token])
  rescue ActiveRecord::RecordNotFound
    @alert = nil
  end
end
