class User < ApplicationRecord
  has_secure_token :auth_token

  has_many :oauth_providers, dependent: :delete_all
  has_many :api_tokens, dependent: :destroy

  normalizes :email, with: -> { it.strip.downcase }

  validates :name, :email, presence: true
  validates :email, uniqueness: true

  scope :admins, -> { where(admin: true) }
end
