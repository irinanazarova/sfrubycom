class CloudCard < ApplicationRecord
  include Revisable

  belongs_to :team, class_name: "Conference::Team", counter_cache: true

  has_one_attached :sprite

  validates :person_name, presence: true
  validates :url, presence: true, uniqueness: {scope: :team_id}, format: {with: %r{\Ahttps://\S+\z}}
end
