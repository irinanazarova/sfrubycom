class Company < ApplicationRecord
  UNICORN_VALUATION_USD = 1_000_000_000

  has_one_attached :startup_logo do |logo|
    logo.variant :card, resize_to_limit: [480, 224], format: :webp, process: :later
  end

  normalizes :slug, with: -> { it.strip.downcase.tr("_", "-") }

  validates :slug, :name, :url, presence: true
  validates :slug, uniqueness: true, format: {with: /\A[a-z0-9]+(?:-[a-z0-9]+)*\z/}
  validates :url, :funding_url, :valuation_url, :news_url, format: {with: %r{\Ahttps?://\S+\z}}, allow_blank: true
  validates :founded_year, numericality: {only_integer: true, in: 1990..2100}, allow_nil: true
  validates :valuation_usd, numericality: {only_integer: true, greater_than: 0}, allow_nil: true
  validate :startup_logo_resizable, if: -> { startup_logo.attached? }

  scope :startups, -> { where(startup: true) }
  scope :demos_first, -> { order(arel_table[:demo_youtube_id].eq(nil), :id) }

  def to_param = slug

  def unicorn? = valuation_usd.to_i >= UNICORN_VALUATION_USD

  def demo? = demo_youtube_id.present?

  private

  def startup_logo_resizable
    errors.add(:startup_logo, :not_resizable) unless startup_logo.variable?
  end
end
