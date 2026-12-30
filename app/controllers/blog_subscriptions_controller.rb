class BlogSubscriptionsController < ApplicationController
  include EmailLimited

  limit_emails to: -> { subscription_form.email }, with: -> { refuse_request }, if: -> { subscription_form.valid? && !subscription_form.address_confirmed? }

  def create
    if subscription_form.save
      render partial: "requested", locals: {subscribed: subscription_form.address_confirmed?}
    else
      render partial: "form", locals: {form: subscription_form}, status: :unprocessable_content
    end
  end

  private

  def subscription_form
    @subscription_form ||= BlogSubscriptionRequestForm.new(**params.expect(blog_subscription: [:email]), confirmed_addresses: current_user&.confirmed_addresses.to_a)
  end

  def refuse_request
    subscription_form.errors.add(:base, t("blog_subscriptions.create.too_many"))
    render partial: "form", locals: {form: subscription_form}, status: :too_many_requests
  end
end
