class Talk < ApplicationRecord
  include Revisable

  KINDS = %w[keynote talk lightning workshop panel demo].freeze
  PLACEHOLDER_TITLE = /\A\s*(?:tbd|tba|to be (?:announced|decided|confirmed))\.?\s*\z/i

  belongs_to :conference, optional: true
  belongs_to :event, optional: true
  belongs_to :company, optional: true
  has_many :speakers, -> { order(:position) }, class_name: "Talk::Speaker", dependent: :delete_all, inverse_of: :talk
  has_many :people, through: :speakers
  has_one :video_chapter, class_name: "Video::Chapter", dependent: :delete

  enum :kind, KINDS.index_with(&:itself), validate: true

  validates :slug, :title, presence: true
  validates :slug, uniqueness: true
  validates :cfp_id, uniqueness: true, allow_nil: true
  validate :held_somewhere

  def display_title = cfp_title_published? ? cfp_title : title

  def cfp_title_published? = cfp_title.present? && !PLACEHOLDER_TITLE.match?(cfp_title)

  private

  def held_somewhere
    errors.add(:base, :held_nowhere) unless conference_id || event_id || conference || event
  end
end
