class SponsorPackage < ApplicationRecord
  include Revisable

  BANK_TRANSFER_MIN_PRICE_USD = 10_000

  belongs_to :conference

  normalizes :emoji, :badge, :payment_url, :price_label, :contact_label, with: -> { it.strip.presence }

  validates :name, :summary, presence: true
  validates :name, uniqueness: {scope: :conference_id}
  validates :price_usd, numericality: {only_integer: true, greater_than: 0}, allow_nil: true
  validates :payment_url, format: {with: HTTPS_URL}, allow_nil: true
  validates :slots, numericality: {only_integer: true, greater_than: 0}, allow_nil: true
  validates :slots_claimed, numericality: {only_integer: true, greater_than_or_equal_to: 0}
  validates :slots_claimed, numericality: {less_than_or_equal_to: :slots}, if: :slots
  validate :benefits_are_text

  def sold_out? = slots.present? && slots_claimed >= slots

  def available? = on_sale? && !sold_out? && !conference.over?

  def payable_online? = payment_url.present? && available?

  def offers_bank_transfer? = payable_online? && price_usd.to_i >= BANK_TRANSFER_MIN_PRICE_USD

  private

  def benefits_are_text
    errors.add(:benefits, :invalid) unless benefits.is_a?(Array) && benefits.all?(String)
  end
end
