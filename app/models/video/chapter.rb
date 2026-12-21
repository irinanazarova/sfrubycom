class Video::Chapter < ApplicationRecord
  self.table_name = "video_chapters"

  OPEN_MIC_TITLE_PATTERNS = [
    "announc", "hiring", "open mic", "stand[\\s-]?up", "q&a", "newsletter", "office hours", "\\bupdates?\\b", "recap", "\\bpsa\\b",
    "pre-vetted", "looking for", "job seeker", "sponsorship", "opening words"
  ].freeze
  OPEN_MIC_TITLE = Regexp.new(OPEN_MIC_TITLE_PATTERNS.join("|"), Regexp::IGNORECASE)
  SHORTEST_TALK_DURATION = 12.minutes

  belongs_to :video
  belongs_to :talk

  validates :talk, uniqueness: true
  validates :position, numericality: {only_integer: true, greater_than_or_equal_to: 0}
  validates :start_second, numericality: {only_integer: true, greater_than_or_equal_to: 0}, allow_nil: true

  def watch_url = video.watch_url(start_second: start_second.to_i)

  def open_mic_slot?(next_chapter)
    open_mic? || OPEN_MIC_TITLE.match?(talk.title) || seconds_until(next_chapter)&.then { it < SHORTEST_TALK_DURATION } || false
  end

  private

  def seconds_until(next_chapter)
    next_chapter.start_second - start_second if start_second.to_i.positive? && next_chapter&.start_second.to_i > start_second
  end
end
