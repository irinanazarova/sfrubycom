class Proposal < ApplicationRecord
  DURATIONS_MINUTES = [10, 20, 30].freeze
  TITLE_MAX_LENGTH = 120
  DESCRIPTION_MAX_LENGTH = 3_000
  SHORT_TEXT_MAX_LENGTH = 120
  MAX_LINKS = 5

  belongs_to :user
  has_many :offered_dates, class_name: "Proposal::OfferedDate", dependent: :delete_all, inverse_of: :proposal
  has_many :events, -> { soonest_first }, through: :offered_dates

  normalizes :title, :speaker_name, with: -> { it.squish }
  normalizes :company_name, with: -> { it.squish.presence }
  normalizes :description, with: -> { it.gsub("\r\n", "\n").strip }

  validates :title, presence: true, length: {maximum: TITLE_MAX_LENGTH}
  validates :description, presence: true, length: {maximum: DESCRIPTION_MAX_LENGTH}
  validates :speaker_name, presence: true, length: {maximum: SHORT_TEXT_MAX_LENGTH}
  validates :company_name, length: {maximum: SHORT_TEXT_MAX_LENGTH}
  validates :duration_minutes, inclusion: {in: DURATIONS_MINUTES}
  validates :links, length: {maximum: MAX_LINKS}
  validate :links_lead_to_a_site, :some_date

  scope :standing, -> { where(withdrawn_at: nil) }
  scope :newest_first, -> { order(created_at: :desc, id: :desc) }

  def links_text = links.join("\n")

  def links_text=(text)
    self.links = Person::SocialLink.parse([text]).map(&:url)
  end

  def withdrawn? = withdrawn_at.present?

  def revise(attributes)
    with_lock { (!withdrawn? && update(attributes)) || raise(ActiveRecord::Rollback) }
  end

  def withdraw(at: Time.current)
    with_lock { !withdrawn? && update_columns(withdrawn_at: at, updated_at: at) }
  end

  private

  def links_lead_to_a_site
    errors.add(:links, :invalid) unless links.all? { URI.parse(it).host&.include?(".") }
  end

  def some_date
    errors.add(:offered_dates, :blank) if events.empty? && !open_to_later_dates?
  end
end
