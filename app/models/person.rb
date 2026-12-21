class Person < ApplicationRecord
  include Revisable

  has_one_attached :photo do |attachable|
    attachable.variant :portrait, resize_to_fill: [480, 600], format: :webp, process: :later
  end
  has_many :talk_speakers, class_name: "Talk::Speaker", dependent: :restrict_with_error
  has_many :talks, through: :talk_speakers
  has_many :crew_memberships, class_name: "Conference::CrewMember", dependent: :restrict_with_error

  normalizes :slug, with: -> { it.strip.downcase.tr("_", "-") }

  validates :slug, :name, presence: true
  validates :slug, uniqueness: true, format: {with: /\A[a-z0-9]+(?:-[a-z0-9]+)*\z/}

  def to_param = slug

  def social_links = Person::SocialLink.parse(socials)
end
