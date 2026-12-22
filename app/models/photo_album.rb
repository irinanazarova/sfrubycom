class PhotoAlbum < ApplicationRecord
  include Revisable

  PHOTO_URL_FORMAT = %r{\Ahttps://\S+\z}

  belongs_to :conference, optional: true
  belongs_to :event, optional: true

  normalizes :slug, with: -> { it.strip.downcase }
  normalizes :description, :author, with: -> { it.strip.presence }

  validates :slug, :title, presence: true
  validates :slug, uniqueness: true
  validates :event, absence: true, if: :conference
  validate :photo_urls_are_https

  scope :featured_first, -> { order(featured: :desc, position: :asc, id: :asc) }

  def photos_count = photo_urls.size

  private

  def photo_urls_are_https
    errors.add(:photo_urls, :invalid) unless photo_urls.is_a?(Array) && photo_urls.all? { it.is_a?(String) && PHOTO_URL_FORMAT.match?(it) }
  end
end
