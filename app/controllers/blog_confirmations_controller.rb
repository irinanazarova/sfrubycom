class BlogConfirmationsController < ApplicationController
  before_action :set_confirmation

  def show
  end

  def update
    BlogSubscription.find_or_create_by!(email: @confirmation.email)
    redirect_to posts_path, status: :see_other, notice: t(".subscribed", email: @confirmation.email)
  end

  private

  def set_confirmation
    @confirmation = BlogSubscription::ConfirmationToken.lookup(params[:token])
    redirect_to posts_path, alert: t("blog_confirmations.invalid") unless @confirmation
  end
end
