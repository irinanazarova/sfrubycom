class Post < ApplicationRecord
  include Revisable
  include Sluggable

  LOOKS = %w[article wrapped].freeze

  belongs_to :author, class_name: "Person"
  belongs_to :event, optional: true

  has_one_attached :share_image

  enum :look, LOOKS.index_with(&:itself), validate: true, scopes: false

  normalizes :summary, with: -> { it.squish.presence }

  before_validation -> { self.slug = title.to_s.parameterize }, if: -> { slug.blank? }

  validates :title, :body, presence: true
  validates :summary, presence: true, if: :published_at?

  scope :published, ->(now = Time.current) { where(published_at: ..now) }
  scope :newest_first, -> { order(published_at: :desc, id: :desc) }

  def published? = published_at.present? && published_at.past?

  def publish(at: Time.current) = published? || update(published_at: at)

  def unpublish = update(published_at: nil)

  def record_email(at: Time.current)
    with_lock { published? && emailed_at.nil? && update(emailed_at: at) }
  end

  def document = Post::Document.new(body)
end
