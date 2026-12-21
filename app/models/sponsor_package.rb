class SponsorPackage < ApplicationRecord
  include Revisable

  belongs_to :conference

  normalizes :emoji, :badge, :payment_url, :price_label, :contact_label, with: -> { it.strip.presence }

  validates :name, :summary, presence: true
  validates :name, uniqueness: {scope: :conference_id}
  validates :price_usd, numericality: {only_integer: true, greater_than: 0}, allow_nil: true
  validates :payment_url, format: {with: %r{\Ahttps://\S+\z}}, allow_nil: true
  validates :slots, numericality: {only_integer: true, greater_than: 0}, allow_nil: true
  validates :slots_claimed, numericality: {only_integer: true, greater_than_or_equal_to: 0}
  validates :slots_claimed, numericality: {less_than_or_equal_to: :slots}, if: :slots
  validate :benefits_are_text

  def sold_out? = slots.present? && slots_claimed >= slots

  def available? = on_sale? && !sold_out?

  private

  def benefits_are_text
    errors.add(:benefits, :invalid) unless benefits.is_a?(Array) && benefits.all?(String)
  end
end
