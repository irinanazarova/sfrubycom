class Person < ApplicationRecord
  include Revisable

  has_one_attached :photo
  has_many :talk_speakers, class_name: "Talk::Speaker", dependent: :restrict_with_error
  has_many :talks, through: :talk_speakers

  normalizes :slug, with: -> { it.strip.downcase.tr("_", "-") }

  validates :slug, :name, presence: true
  validates :slug, uniqueness: true, format: {with: /\A[a-z0-9]+(?:-[a-z0-9]+)*\z/}

  def to_param = slug
end
