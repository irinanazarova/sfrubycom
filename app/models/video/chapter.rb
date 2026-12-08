class Video::Chapter < ApplicationRecord
  self.table_name = "video_chapters"

  belongs_to :video
  belongs_to :talk

  validates :talk, uniqueness: true
  validates :position, numericality: {only_integer: true, greater_than_or_equal_to: 0}
  validates :start_second, numericality: {only_integer: true, greater_than_or_equal_to: 0}, allow_nil: true

  def watch_url = video.watch_url(start_second: start_second.to_i)
end
