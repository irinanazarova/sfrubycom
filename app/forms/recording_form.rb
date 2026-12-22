class RecordingForm < ApplicationForm
  self.model_name = "Recording"

  MAX_SLUG_CHARACTERS = 75
  private_constant :MAX_SLUG_CHARACTERS

  attr_accessor :event
  attr_reader :talks

  attribute :youtube_url
  normalizes :youtube_url, with: -> { it.strip }

  validates :youtube_id, presence: true
  validate :youtube_id_free
  validate :talks_valid
  validate :talks_not_deleted_elsewhere

  def self.of(event)
    chapters = event.recording&.chapters.to_a
    unrecorded_talks = event.talks.select { it.video_chapter.nil? }
    new(event:, youtube_url: event.recording&.watch_url, talks: [*chapters.map { TalkRow.of(it.talk, it) }, *unrecorded_talks.map { TalkRow.of(it) }])
  end

  def talks=(rows)
    rows = rows.values if rows.respond_to?(:values)
    @talks = rows.map { it.is_a?(TalkRow) ? it : TalkRow.new(it) }.reject(&:empty?)
  end

  def youtube_id = Video.youtube_id_in(youtube_url)

  def kept_talks = talks.to_a.reject(&:removed)

  private

  def submit!
    video = event.recording || event.videos.new(title: event.name, recorded_on: event.local_date)
    video.update!(youtube_id:)
    event.talks.where(id: talks.to_a.select(&:removed).map(&:talk_id)).destroy_all
    in_recording_order.each_with_index { |row, position| save_talk(row, video, position) }
    video
  end

  def in_recording_order
    latest_start = 0
    kept_talks.each_with_index.sort_by { |row, index| [latest_start = row.start_second || latest_start, index] }.map(&:first)
  end

  def save_talk(row, video, position)
    talk = row.talk_id ? event.talks.find(row.talk_id) : event.talks.new(kind: "talk", slug: Talk.unused_slug(slug_base(row.title)))
    talk.update!(title: row.title)
    talk.credit_speakers!(row.credits) unless talk.speaker_credits_text == row.speakers
    return if row.talk_id && talk.video_chapter.nil? && row.start_second.nil?

    chapter = talk.video_chapter || talk.build_video_chapter
    chapter.update!(video:, position:, start_second: row.start_second, open_mic: row.open_mic, summary: row.summary.presence)
  end

  def slug_base(title)
    "meetup-#{event.local_date.strftime("%Y-%m")}-#{title}".parameterize.truncate(MAX_SLUG_CHARACTERS, separator: "-", omission: "")
  end

  def youtube_id_free
    other_video = Video.excluding(event.recording).find_by(youtube_id:)
    errors.add(:youtube_id, :taken, title: other_video.title) if other_video
  end

  def talks_valid
    invalid_count = kept_talks.count(&:invalid?)
    errors.add(:talks, :invalid, count: invalid_count) if invalid_count.positive?
  end

  def talks_not_deleted_elsewhere
    errors.add(:talks, :deleted_elsewhere) if (kept_talks.filter_map(&:talk_id) - event.talks.ids).any?
  end
end
