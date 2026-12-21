class ScheduleBlock < ApplicationRecord
  include Revisable

  KINDS = %w[doors welcome break lunch keynote talks event].freeze
  SESSION_KINDS = %w[keynote talks].freeze
  AUDIENCES = %w[everyone small_teams big_teams].freeze
  TRACKS = %w[main blackbox workshop].freeze

  belongs_to :conference
  has_many :slots, -> { order(:position) }, class_name: "ScheduleBlock::Slot", dependent: :delete_all, inverse_of: :schedule_block
  has_many :talks, through: :slots
  has_one :conversation_group, dependent: :delete

  enum :kind, KINDS.index_with(&:itself), validate: true
  enum :audience, AUDIENCES.index_with(&:itself), validate: {allow_nil: true}, prefix: :for
  enum :track, TRACKS.index_with(&:itself), validate: {allow_nil: true}, suffix: true

  validates :starts_at, :ends_at, presence: true
  validates :ends_at, comparison: {greater_than_or_equal_to: :starts_at}, if: :starts_at?
  validates :title, presence: true, unless: :sessions?
  validates :url, format: {with: %r{\A(?:https://|mailto:)\S+\z}}, allow_blank: true

  scope :in_stage_order, -> { order(:starts_at).in_order_of(:track, [nil, *TRACKS], filter: false) }

  def sessions? = kind.in?(SESSION_KINDS)

  def startup_demos? = slots.many? && slots.all? { it.talk.demo? }

  def timed_slots? = slots.many? && !startup_demos?

  def luma_url?
    host = URI.parse(url.to_s).host.to_s
    host == "luma.com" || host.end_with?(".luma.com")
  rescue URI::InvalidURIError
    false
  end

  def local_date = starts_at.in_time_zone(conference.time_zone).to_date
end
