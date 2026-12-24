class BlogSubscriptionRequestForm < ApplicationForm
  self.model_name = "BlogSubscription"

  attribute :email
  attribute :confirmed_addresses, default: -> { [] }

  normalizes :email, with: -> { BlogSubscription.normalize_value_for(:email, it) }

  validates :email, format: {with: URI::MailTo::EMAIL_REGEXP}

  def address_confirmed? = confirmed_addresses.include?(email)

  private

  def submit!
    if address_confirmed?
      BlogSubscription.find_or_create_by!(email:)
    elsif !BlogSubscription.exists?(email:)
      BlogSubscriptionMailer.with(email:).confirmation.deliver_later
    end
    true
  end
end
