class SponsorTier < ApplicationRecord
  belongs_to :conference
  has_many :sponsorships, -> { order(:position) }, dependent: :delete_all, inverse_of: :sponsor_tier
  has_many :companies, through: :sponsorships

  validates :name, presence: true, uniqueness: {scope: :conference_id}

  scope :job_board, -> { where(job_board: true) }
end
