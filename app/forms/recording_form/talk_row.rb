class RecordingForm::TalkRow
  include ActiveModel::API
  include ActiveModel::Attributes
  include ActiveModel::Attributes::Normalization

  attr_accessor :unrecorded

  attribute :talk_id, :integer
  attribute :start
  attribute :title
  attribute :speakers
  attribute :open_mic, :boolean, default: false
  attribute :summary
  attribute :removed, :boolean, default: false

  normalizes :start, :title, :speakers, with: -> { it.squish }
  normalizes :summary, with: -> { it.strip }

  validates :title, presence: true
  validates :start, format: {with: Video::Timestamp::FORMAT}, allow_blank: true
  validate :speakers_sluggable

  def self.of(talk, chapter = nil)
    new(talk_id: talk.id, unrecorded: chapter.nil?, title: talk.title, speakers: talk.speaker_credits_text,
      start: Video::Timestamp.format(chapter&.start_second), open_mic: chapter&.open_mic, summary: chapter&.summary)
  end

  def start_second = Video::Timestamp.parse(start)

  def credits = Talk::SpeakerCredit.parse_list(speakers)

  def empty? = talk_id.nil? && [start, title, speakers, summary].all?(&:blank?)

  private

  def speakers_sluggable
    errors.add(:speakers, :not_sluggable) unless credits.all?(&:sluggable?)
  end
end
