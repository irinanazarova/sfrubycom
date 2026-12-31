class Video < ApplicationRecord
  YOUTUBE_ID_FORMAT = YoutubeUrl::ID
  OPENING_ADDRESS_2026_YOUTUBE_ID = "IC0vY5NACpM"
  EMBED_RELATED_FROM_SAME_CHANNEL = {rel: 0}.freeze

  belongs_to :event, optional: true
  belongs_to :conference, optional: true
  belongs_to :presenter_company, class_name: "Company", optional: true
  has_many :chapters, -> { order(:position) }, class_name: "Video::Chapter", dependent: :delete_all, inverse_of: :video
  has_many :talks, through: :chapters

  normalizes :series, :presenter_name, :presenter_role, :interviewer_name, :summary, :description, with: -> { it.strip.presence }

  validates :youtube_id, :title, :recorded_on, presence: true
  validates :youtube_id, uniqueness: true, format: {with: YOUTUBE_ID_FORMAT}
  validates :position, numericality: {only_integer: true, greater_than_or_equal_to: 0}
  validates :duration_seconds, numericality: {only_integer: true, greater_than: 0}, allow_nil: true

  scope :meetup_recordings, -> { where.associated(:event) }
  scope :conference_videos, -> { where.associated(:conference) }
  scope :newest_first, -> { order(recorded_on: :desc, position: :asc, id: :desc) }

  def self.youtube_id_in(link_or_id) = link_or_id.to_s[YOUTUBE_ID_FORMAT] || YoutubeUrl.parse(link_or_id.to_s)&.youtube_id

  def meetup_recording? = event.present?

  def conference_talk = chapters.first&.talk

  def chapter_at(second)
    return chapters.first if chapters.one?

    chapters.select { it.start_second && it.start_second <= second }.last
  end

  def duration = duration_seconds&.seconds

  def thumbnail_url(quality: "hqdefault") = "https://img.youtube.com/vi/#{youtube_id}/#{quality}.jpg"

  def hosted_only? = presenter_name.blank? && interviewer_name.present?

  def self.watch_url(youtube_id, start_second: 0) = "https://www.youtube.com/watch?#{{v: youtube_id, t: start_second.nonzero?}.compact.to_query}"

  def self.opening_address_2026 = find_by(youtube_id: OPENING_ADDRESS_2026_YOUTUBE_ID)

  def watch_url(start_second: 0) = self.class.watch_url(youtube_id, start_second:)

  def embed_url(start_second: 0, autoplay: false)
    "https://www.youtube-nocookie.com/embed/#{youtube_id}?#{{start: start_second.nonzero?, **EMBED_RELATED_FROM_SAME_CHANNEL, autoplay: (1 if autoplay)}.compact.to_query}"
  end
end
