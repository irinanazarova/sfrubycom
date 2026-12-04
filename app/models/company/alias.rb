class Company::Alias < ApplicationRecord
  LEGAL_SUFFIX = /[,\s]+(?:inc|llc|ltd|corp|corporation|co|gmbh)\.?\z/i
  PARENTHETICAL = /\s*\([^)]*\)/

  belongs_to :company

  normalizes :name, with: -> { it.gsub(PARENTHETICAL, "").sub(LEGAL_SUFFIX, "").squish.downcase }

  validates :name, presence: true, uniqueness: true
end
