class Sponsorship < ApplicationRecord
  include Revisable

  belongs_to :sponsor_tier
  belongs_to :company

  validates :company, uniqueness: {scope: :sponsor_tier_id}
end
