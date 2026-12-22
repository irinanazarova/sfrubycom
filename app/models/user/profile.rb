class User::Profile < ApplicationRecord
  HANDLE_FORMAT = /\A[A-Za-z0-9_-]+\z/
  AVATAR_URL = "https://avatars.githubusercontent.com/u/%{github_uid}?s=%{size_px}"
  AVATAR_SIZE_PX = 192
  LINKEDIN_URL = %r{\Ahttps://(?:[a-z]+\.)?linkedin\.com/\S*\z}
  SHORT_TEXT_MAX_LENGTH = 120
  BIO_MAX_LENGTH = 1_000

  belongs_to :user

  normalizes :headline, :location, :bio, with: -> { it.strip.presence }
  normalizes :website_url, :linkedin_url, with: -> { it.strip.presence&.then { |url| url.match?(%r{\Ahttps?://}i) ? url : "https://#{url}" } }

  validates :user, uniqueness: true
  validates :handle, uniqueness: {case_sensitive: false}, format: {with: HANDLE_FORMAT}, allow_nil: true
  validates :headline, :location, length: {maximum: SHORT_TEXT_MAX_LENGTH}
  validates :bio, length: {maximum: BIO_MAX_LENGTH}
  validates :website_url, :linkedin_url, web_url: true, allow_nil: true
  validates :linkedin_url, format: {with: LINKEDIN_URL}, allow_nil: true
  validates :published, absence: true, unless: :handle?

  scope :published, -> { where(published: true) }

  def self.claim_handle!(user:, handle:)
    transaction do
      where(handle:).where.not(user:).find_each { it.update!(handle: nil, published: false) }
      find_or_initialize_by(user:).update!(handle:)
    end
  end

  def talks_newest_first = user.talks.includes(:event, :conference, :video).sort_by(&:held_on).reverse

  def shown_gatherings = shows_attendance? ? user.attended_gatherings : []

  def github_url = "https://github.com/#{handle}"

  def avatar_url = user.github_uid&.then { |github_uid| format(AVATAR_URL, github_uid:, size_px: AVATAR_SIZE_PX) }
end
