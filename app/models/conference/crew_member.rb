class Conference::CrewMember < ApplicationRecord
  self.table_name = "conference_crew_members"

  include Revisable

  ROLES = %w[organizer volunteer].freeze

  belongs_to :conference
  belongs_to :person

  has_one_attached :sprite

  enum :role, ROLES.index_with(&:itself), validate: true

  scope :by_name, -> { joins(:person).includes(:person).with_attached_sprite.order(Person.arel_table[:name].lower) }

  validates :person, uniqueness: {scope: :conference_id}
  validates :cloud_card_url, format: {with: %r{\Ahttps://\S+\z}}, allow_blank: true
end
