class BlogSubscription < ApplicationRecord
  CONFIRMATION_TTL = 3.days

  normalizes :email, with: -> { User.normalize_value_for(:email, it) }

  validates :email, format: {with: URI::MailTo::EMAIL_REGEXP}, uniqueness: true
end
