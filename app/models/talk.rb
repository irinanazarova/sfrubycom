class Talk < ApplicationRecord
  include Revisable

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

  def held_on = event&.local_date || conference.starts_on

  def speaker_names = speakers.map { it.person.name }

  def speaker_company_names = speakers.filter_map(&:company).map(&:name).uniq

  private

  def published(cfp_text) = (cfp_text if cfp_text.present? && !PLACEHOLDER_TEXT.match?(cfp_text))

  def held_somewhere
    errors.add(:base, :held_nowhere) unless conference_id || event_id || conference || event
  end
end
