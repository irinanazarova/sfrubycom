class User < ApplicationRecord
  has_secure_token :auth_token

  has_many :oauth_providers, dependent: :delete_all

  normalizes :email, with: -> { it.strip.downcase }

  validates :name, :email, presence: true
  validates :email, uniqueness: true
end
