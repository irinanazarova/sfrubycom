class Company::Alias < ApplicationRecord
  include Revisable

  LEGAL_SUFFIX = /[,\s]+(?:inc|llc|ltd|corp|corporation|gmbh)\.?\z/i
  PARENTHETICAL = /\s*\([^)]*\)/

  belongs_to :company

  normalizes :name, with: -> { it.gsub(PARENTHETICAL, "").gsub(/\p{Extended_Pictographic}/, "").squish.sub(LEGAL_SUFFIX, "").downcase }

  validates :name, presence: true, uniqueness: true
end
