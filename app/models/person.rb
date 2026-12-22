class Person < ApplicationRecord
  include Revisable
  include Sluggable

  has_one_attached :photo do |attachable|
    attachable.variant :portrait, resize_to_fill: [480, 600], format: :webp, process: :later
  end
  has_many :talk_speakers, class_name: "Talk::Speaker", dependent: :restrict_with_error
  has_many :talks, through: :talk_speakers
  has_many :crew_memberships, class_name: "Conference::CrewMember", dependent: :restrict_with_error

  validates :name, presence: true

  def latest_sprite
    talk_speakers.includes(talk: [:event, :conference]).with_attached_sprite.sort_by { it.talk.held_on }.reverse.map(&:sprite).find(&:attached?)
  end

  def social_links = Person::SocialLink.parse(socials)
end
