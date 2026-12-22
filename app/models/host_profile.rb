class HostProfile < ApplicationRecord
  include Revisable

  RUBY_TAG = /\ABuilt with (?:Rails|Ruby)\z/

  belongs_to :company

  validates :summary, presence: true
  validates :company, uniqueness: true
  validates :ruby_source_url, web_url: true, allow_blank: true

  def ruby_tag? = RUBY_TAG.match?(tag.to_s)
end
