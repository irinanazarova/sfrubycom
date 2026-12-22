class SponsorTier < ApplicationRecord
  include Revisable

  LOGO_SIZES = %w[xl lg md sm xs].freeze
  LARGE_LOGO_SIZES = %w[xl lg].freeze
  HEADING_TONES = %w[accent community emerald muted].freeze

  belongs_to :conference
  has_many :sponsorships, -> { order(:position) }, dependent: :delete_all, inverse_of: :sponsor_tier
  has_many :companies, through: :sponsorships

  enum :logo_size, LOGO_SIZES.index_with(&:itself), validate: true, prefix: :logo
  enum :heading_tone, HEADING_TONES.index_with(&:itself), validate: true, prefix: :heading

  validates :name, presence: true, uniqueness: {scope: :conference_id}

  scope :job_board, -> { where(job_board: true) }
  scope :sponsoring, -> { where(organizers: false) }
  scope :organizing, -> { where(organizers: true) }
  scope :large_logos, -> { where(logo_size: LARGE_LOGO_SIZES) }
  scope :headline, -> { sponsoring.large_logos }
  scope :with_company_logos, -> { includes(sponsorships: {company: {logo_attachment: :blob}}) }
end
