class BlogUnsubscriptionsController < ApplicationController
  include UnsubscribedByLink

  before_action :set_subscription

  def show
  end

  def create
    @subscription&.destroy!
    @subscription = nil
    render :show
  end

  private

  def set_subscription
    @subscription = BlogSubscription.find_by_token_for!(:unsubscribe, params[:blog_subscription_token])
  rescue ActiveRecord::RecordNotFound
    @subscription = nil
  end
end
