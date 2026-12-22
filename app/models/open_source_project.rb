class OpenSourceProject < ApplicationRecord
  include Revisable

  belongs_to :company

  validates :name, :url, presence: true
  validates :name, uniqueness: {scope: :company_id}
  validates :url, format: {with: WebUrlValidator::FORMAT}
end
