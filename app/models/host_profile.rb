class HostProfile < ApplicationRecord
  include Revisable

  RUBY_TAG = /\ABuilt with (?:Rails|Ruby)\z/

  belongs_to :company

  validates :summary, presence: true
  validates :company, uniqueness: true
  def ruby_tag? = RUBY_TAG.match?(tag.to_s)

  validates :ruby_source_url, format: {with: %r{\Ahttps?://\S+\z}}, allow_blank: true
end
