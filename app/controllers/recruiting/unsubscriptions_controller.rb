class Recruiting::UnsubscriptionsController < ApplicationController
  include UnsubscribedByLink

  before_action :set_recruiter

  def show
  end

  def create
    @recruiter&.update!(summary_frequency: "off")
    render :show
  end

  private

  def set_recruiter
    @recruiter = Recruiter.find_by_token_for!(:unsubscribe, params[:recruiter_token])
  rescue ActiveRecord::RecordNotFound
    @recruiter = nil
  end
end
