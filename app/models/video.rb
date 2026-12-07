class Video < ApplicationRecord
  YOUTUBE_ID_FORMAT = /\A[\w-]{11}\z/

  belongs_to :event, optional: true
  has_many :chapters, -> { order(:start_second) }, class_name: "Video::Chapter", dependent: :delete_all, inverse_of: :video
  has_many :talks, through: :chapters

  validates :youtube_id, :title, presence: true
  validates :youtube_id, uniqueness: true, format: {with: YOUTUBE_ID_FORMAT}

  scope :meetup_recordings, -> { joins(:event).merge(Event.meetup) }
  scope :newest_first, -> { left_joins(:event).order(Event.arel_table[:starts_at].desc, id: :desc) }

  def watch_url(start_second: 0) = "https://www.youtube.com/watch?#{{v: youtube_id, t: start_second.nonzero?}.compact.to_query}"
end
