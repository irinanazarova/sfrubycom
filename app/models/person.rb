class Person < ApplicationRecord
  include Revisable
  include Sluggable
  include SlugNumberable

  belongs_to :user, optional: true
  has_one_attached :photo do |attachable|
    attachable.variant :portrait, resize_to_fill: [480, 600], format: :webp, process: :later
  end
  has_many :talk_speakers, class_name: "Talk::Speaker", dependent: :restrict_with_error
  has_many :talks, through: :talk_speakers
  has_many :crew_memberships, class_name: "Conference::CrewMember", dependent: :restrict_with_error

  validates :name, presence: true

  def self.identify(name)
    slug = name.parameterize
    where("lower(name) = lower(?)", name).or(where(slug:)).order(:id).find { it.name.parameterize == slug }
  end

  def self.identify_or_create!(name)
    identify(name) || create!(name:, slug: unused_slug(name.parameterize))
  end

  def latest_credit = Talk::SpeakerCredit.new(name:, company_name: talk_speakers.max_by(&:id)&.company&.name)

  def latest_sprite
    talk_speakers.includes(talk: [:event, :conference]).with_attached_sprite.sort_by { it.talk.held_on }.reverse.map(&:sprite).find(&:attached?)
  end

  def social_links = Person::SocialLink.parse(socials)
end
