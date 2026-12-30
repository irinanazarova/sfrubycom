class Proposal < ApplicationRecord
  DURATIONS_MINUTES = [10, 20, 30].freeze
  TITLE_MAX_LENGTH = 120
  DESCRIPTION_MAX_LENGTH = 3_000
  SHORT_TEXT_MAX_LENGTH = 120
  MAX_LINKS = 5
  LINK_MAX_LENGTH = 500
  LINK_SEPARATORS = /[\s,;]*\s+/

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
    self.links = text.to_s.strip.split(LINK_SEPARATORS).compact_blank.map { it.match?(%r{\Ahttps?://}i) ? it : "https://#{it}" }.uniq
  end

  def event_ids=(ids)
    super(Event.where(id: ids).ids)
  end

  def withdrawn? = withdrawn_at.present?

  def revise(attributes)
    dates_last = attributes.to_h.symbolize_keys.partition { |name, _| name != :event_ids }.flatten(1).to_h
    with_lock { (!withdrawn? && update(dates_last)) || raise(ActiveRecord::Rollback) }
  rescue ActiveRecord::RecordInvalid
    errors.add(:offered_dates, :invalid)
    false
  end

  def withdraw(at: Time.current)
    with_lock { !withdrawn? && update_columns(withdrawn_at: at, updated_at: at) }
  end

  private

  def links_lead_to_a_site
    links.each do |link|
      errors.add(:links, :invalid, link: link.truncate(SHORT_TEXT_MAX_LENGTH)) unless link.length <= LINK_MAX_LENGTH && site?(link)
    end
  end

  def site?(link)
    URI.parse(link).host.to_s.include?(".")
  rescue URI::InvalidURIError
    false
  end

  def some_date
    errors.add(:offered_dates, :blank) if events.empty? && !open_to_later_dates?
  end
end
