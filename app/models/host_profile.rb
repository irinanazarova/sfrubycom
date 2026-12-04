class HostProfile < ApplicationRecord
  belongs_to :company

  validates :summary, presence: true
  validates :company, uniqueness: true
  validates :ruby_source_url, format: {with: %r{\Ahttps?://\S+\z}}, allow_blank: true
end
