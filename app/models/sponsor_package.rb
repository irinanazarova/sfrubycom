class SponsorPackage < ApplicationRecord
  include Revisable

  belongs_to :conference

  normalizes :emoji, :badge, :payment_url, with: -> { it.strip.presence }

  validates :name, :summary, presence: true
  validates :name, uniqueness: {scope: :conference_id}
  validates :price_usd, numericality: {only_integer: true, greater_than: 0}, allow_nil: true
  validates :payment_url, format: {with: %r{\Ahttps://\S+\z}}, allow_nil: true
  validate :benefits_are_text

  private

  def benefits_are_text
    errors.add(:benefits, :invalid) unless benefits.is_a?(Array) && benefits.all?(String)
  end
end
