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
    @subscription = BlogSubscription.find_by(email: BlogSubscription::UnsubscriptionToken.email_from!(params[:blog_subscription_token]))
  end
end
