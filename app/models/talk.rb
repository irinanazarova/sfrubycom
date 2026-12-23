class Talk < ApplicationRecord
  include Revisable
  include SlugNumberable

  KINDS = %w[keynote talk lightning workshop panel demo].freeze
  PLACEHOLDER_TEXT = /\A\s*(?:tbd|tba|to be (?:announced|decided|confirmed))\.?\s*\z/i

  belongs_to :conference, optional: true
  belongs_to :event, optional: true
  belongs_to :company, optional: true
  has_many :speakers, -> { order(:position) }, class_name: "Talk::Speaker", dependent: :delete_all, inverse_of: :talk
  has_many :people, through: :speakers
  has_one :video_chapter, class_name: "Video::Chapter", dependent: :delete
  has_one :video, through: :video_chapter
  has_one :schedule_slot, class_name: "ScheduleBlock::Slot", dependent: :delete, inverse_of: :talk

  enum :kind, KINDS.index_with(&:itself), validate: true

  validates :slug, :title, presence: true
  validates :slug, uniqueness: true
  validates :cfp_id, uniqueness: true, allow_nil: true
  validate :held_somewhere

  def display_title = published(cfp_title) || title

  def display_abstract = published(cfp_abstract) || description

  def gathering = event || conference

  delegate :held_on, to: :gathering

  def speaker_names = speakers.map { it.person.name }

  def speaker_company_names = speakers.filter_map(&:company).map(&:name).uniq

  def speaker_credits_text = speakers.map { Talk::SpeakerCredit.of(it) }.join(", ")

  def credit_speakers!(credits)
    credited = credits.each_with_index.map do |credit, position|
      speaker = speakers.find { Talk::SpeakerCredit.of(it).name.casecmp?(credit.name) } ||
        speakers.find_or_initialize_by(person: Person.identify_or_create!(credit.name))
      speaker.company = credit.company_name && Company.identify_or_create!(credit.company_name) unless speaker.company&.name == credit.company_name
      speaker.update!(position:)
      speaker
    end
    speakers.where.not(id: credited).delete_all
  end

  private

  def published(cfp_text) = (cfp_text if cfp_text.present? && !PLACEHOLDER_TEXT.match?(cfp_text))

  def held_somewhere
    errors.add(:base, :held_nowhere) unless conference_id || event_id || conference || event
  end
end
